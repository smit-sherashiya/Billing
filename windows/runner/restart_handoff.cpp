#include "restart_handoff.h"

bool FinalizeSingleInstanceAndMaybeRelaunch(
    bool restart_requested, const std::function<void()>& release_single_instance,
    const std::function<bool()>& relaunch) {
  release_single_instance();
  return !restart_requested || relaunch();
}
