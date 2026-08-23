#include "restart_handoff.h"

#include <cassert>
#include <string>
#include <vector>

int main() {
  std::vector<std::string> events;
  const bool restarted = FinalizeSingleInstanceAndMaybeRelaunch(
      true, [&events]() { events.push_back("mutex_released"); },
      [&events]() {
        events.push_back("child_started");
        return true;
      });
  assert(restarted);
  assert((events ==
          std::vector<std::string>{"mutex_released", "child_started"}));

  events.clear();
  const bool normal_exit = FinalizeSingleInstanceAndMaybeRelaunch(
      false, [&events]() { events.push_back("mutex_released"); },
      [&events]() {
        events.push_back("child_started");
        return true;
      });
  assert(normal_exit);
  assert((events == std::vector<std::string>{"mutex_released"}));

  events.clear();
  const bool failed_restart = FinalizeSingleInstanceAndMaybeRelaunch(
      true, [&events]() { events.push_back("mutex_released"); },
      [&events]() {
        events.push_back("child_start_failed");
        return false;
      });
  assert(!failed_restart);
  assert((events == std::vector<std::string>{"mutex_released",
                                             "child_start_failed"}));
  return 0;
}
