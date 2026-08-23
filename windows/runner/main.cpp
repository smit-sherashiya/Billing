#include <flutter/dart_project.h>
#include <flutter/flutter_view_controller.h>
#include <windows.h>

#include "flutter_window.h"
#include "restart_handoff.h"
#include "utils.h"

int APIENTRY wWinMain(_In_ HINSTANCE instance, _In_opt_ HINSTANCE prev,
                      _In_ wchar_t *command_line, _In_ int show_command) {
  const wchar_t kSingleInstanceName[] =
      L"Local\\com.jaytex.SpeedyBill.SingleInstance.v1";
  HANDLE single_instance_mutex =
      ::CreateMutexW(nullptr, FALSE, kSingleInstanceName);
  if (single_instance_mutex == nullptr) {
    ::MessageBoxW(nullptr,
                  L"SpeedyBill could not verify that it is the only running "
                  L"instance. Please try again.",
                  L"SpeedyBill", MB_OK | MB_ICONERROR | MB_SETFOREGROUND);
    return EXIT_FAILURE;
  }
  if (::GetLastError() == ERROR_ALREADY_EXISTS) {
    ::MessageBoxW(nullptr, L"SpeedyBill is already running.", L"SpeedyBill",
                  MB_OK | MB_ICONINFORMATION | MB_SETFOREGROUND);
    ::CloseHandle(single_instance_mutex);
    return EXIT_SUCCESS;
  }

  // Attach to console when present (e.g., 'flutter run') or create a
  // new console when running with a debugger.
  if (!::AttachConsole(ATTACH_PARENT_PROCESS) && ::IsDebuggerPresent()) {
    CreateAndAttachConsole();
  }

  // Initialize COM, so that it is available for use in the library and/or
  // plugins.
  ::CoInitializeEx(nullptr, COINIT_APARTMENTTHREADED);

  flutter::DartProject project(L"data");

  std::vector<std::string> command_line_arguments =
      GetCommandLineArguments();

  project.set_dart_entrypoint_arguments(std::move(command_line_arguments));

  FlutterWindow window(project);
  Win32Window::Point origin(10, 10);
  Win32Window::Size size(1280, 720);
  if (!window.Create(L"SpeedyBill", origin, size)) {
    ::CoUninitialize();
    ::CloseHandle(single_instance_mutex);
    return EXIT_FAILURE;
  }
  window.SetQuitOnClose(true);

  ::MSG msg;
  while (::GetMessage(&msg, nullptr, 0, 0)) {
    ::TranslateMessage(&msg);
    ::DispatchMessage(&msg);
  }

  const bool restart_requested = window.restart_requested();
  ::CoUninitialize();
  const bool shutdown_complete = FinalizeSingleInstanceAndMaybeRelaunch(
      restart_requested,
      [&single_instance_mutex]() {
        ::CloseHandle(single_instance_mutex);
        single_instance_mutex = nullptr;
      },
      []() {
        wchar_t executable_path[MAX_PATH];
        const DWORD path_length =
            ::GetModuleFileNameW(nullptr, executable_path, MAX_PATH);
        if (path_length == 0 || path_length == MAX_PATH) {
          return false;
        }
        STARTUPINFOW startup_info{};
        startup_info.cb = sizeof(startup_info);
        PROCESS_INFORMATION process_info{};
        if (!::CreateProcessW(executable_path, nullptr, nullptr, nullptr, FALSE,
                              CREATE_NEW_PROCESS_GROUP, nullptr, nullptr,
                              &startup_info, &process_info)) {
          return false;
        }
        ::CloseHandle(process_info.hThread);
        ::CloseHandle(process_info.hProcess);
        return true;
      });
  if (!shutdown_complete) {
    ::MessageBoxW(nullptr,
                  L"Data restore completed, but SpeedyBill could not restart "
                  L"automatically. Please start SpeedyBill again.",
                  L"SpeedyBill", MB_OK | MB_ICONERROR | MB_SETFOREGROUND);
    return EXIT_FAILURE;
  }
  return EXIT_SUCCESS;
}
