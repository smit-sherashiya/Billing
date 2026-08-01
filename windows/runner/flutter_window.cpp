#include "flutter_window.h"

#include <optional>
#include <variant>

#include "flutter/generated_plugin_registrant.h"

FlutterWindow::FlutterWindow(const flutter::DartProject& project)
    : project_(project) {}

FlutterWindow::~FlutterWindow() {}

bool FlutterWindow::OnCreate() {
  if (!Win32Window::OnCreate()) {
    return false;
  }

  RECT frame = GetClientArea();

  // The size here must match the window dimensions to avoid unnecessary surface
  // creation / destruction in the startup path.
  flutter_controller_ = std::make_unique<flutter::FlutterViewController>(
      frame.right - frame.left, frame.bottom - frame.top, project_);
  // Ensure that basic setup of the controller was successful.
  if (!flutter_controller_->engine() || !flutter_controller_->view()) {
    return false;
  }
  RegisterPlugins(flutter_controller_->engine());
  backup_guard_channel_ =
      std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
          flutter_controller_->engine()->messenger(),
          "dreamt_billing/backup_guard",
          &flutter::StandardMethodCodec::GetInstance());
  backup_guard_channel_->SetMethodCallHandler(
      [this](const auto& call, auto result) {
        if (call.method_name() == "setCriticalWrite") {
          const auto* critical =
              std::get_if<bool>(call.arguments());
          if (critical == nullptr) {
            result->Error("invalid_argument",
                          "setCriticalWrite requires a boolean value.");
            return;
          }
          critical_backup_write_ = *critical;
          result->Success();
          return;
        }
        if (call.method_name() == "restartApplication") {
          wchar_t executable_path[MAX_PATH];
          const DWORD path_length =
              GetModuleFileNameW(nullptr, executable_path, MAX_PATH);
          if (path_length == 0 || path_length == MAX_PATH) {
            result->Error("restart_failed",
                          "Dreamt Billing could not locate its executable.");
            return;
          }
          STARTUPINFOW startup_info{};
          startup_info.cb = sizeof(startup_info);
          PROCESS_INFORMATION process_info{};
          if (!CreateProcessW(executable_path, nullptr, nullptr, nullptr, FALSE,
                              CREATE_NEW_PROCESS_GROUP, nullptr, nullptr,
                              &startup_info, &process_info)) {
            result->Error("restart_failed",
                          "Dreamt Billing could not start a new process.");
            return;
          }
          CloseHandle(process_info.hThread);
          CloseHandle(process_info.hProcess);
          critical_backup_write_ = false;
          result->Success();
          PostMessage(GetHandle(), WM_CLOSE, 0, 0);
          return;
        }
        result->NotImplemented();
      });
  SetChildContent(flutter_controller_->view()->GetNativeWindow());

  flutter_controller_->engine()->SetNextFrameCallback([&]() {
    this->Show();
  });

  // Flutter can complete the first frame before the "show window" callback is
  // registered. The following call ensures a frame is pending to ensure the
  // window is shown. It is a no-op if the first frame hasn't completed yet.
  flutter_controller_->ForceRedraw();

  return true;
}

void FlutterWindow::OnDestroy() {
  backup_guard_channel_.reset();
  if (flutter_controller_) {
    flutter_controller_ = nullptr;
  }

  Win32Window::OnDestroy();
}

LRESULT
FlutterWindow::MessageHandler(HWND hwnd, UINT const message,
                              WPARAM const wparam,
                              LPARAM const lparam) noexcept {
  // Give Flutter, including plugins, an opportunity to handle window messages.
  if (flutter_controller_) {
    std::optional<LRESULT> result =
        flutter_controller_->HandleTopLevelWindowProc(hwnd, message, wparam,
                                                      lparam);
    if (result) {
      return *result;
    }
  }

  switch (message) {
    case WM_CLOSE:
      if (critical_backup_write_) {
        MessageBoxW(
            hwnd,
            L"Dreamt Billing is finishing a critical local data operation. "
            L"Please wait a moment and close the application again.",
            L"Finishing local data protection", MB_OK | MB_ICONINFORMATION);
        return 0;
      }
      break;
    case WM_FONTCHANGE:
      flutter_controller_->engine()->ReloadSystemFonts();
      break;
  }

  return Win32Window::MessageHandler(hwnd, message, wparam, lparam);
}
