#ifndef RUNNER_RESTART_HANDOFF_H_
#define RUNNER_RESTART_HANDOFF_H_

#include <functional>

// Releases process-owned resources before an optional relaunch. Keeping this
// ordering in one testable helper prevents a restarted process from racing the
// parent's single-instance mutex.
bool FinalizeSingleInstanceAndMaybeRelaunch(
    bool restart_requested, const std::function<void()>& release_single_instance,
    const std::function<bool()>& relaunch);

#endif  // RUNNER_RESTART_HANDOFF_H_
