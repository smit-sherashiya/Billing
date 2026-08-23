cmake_minimum_required(VERSION 3.14)
project(speedybill_runner_native_tests LANGUAGES CXX)

enable_testing()

add_executable(restart_handoff_test
  "restart_handoff_test.cpp"
  "../restart_handoff.cpp"
)
target_include_directories(restart_handoff_test PRIVATE "..")
target_compile_features(restart_handoff_test PRIVATE cxx_std_17)

add_test(NAME restart_handoff_test COMMAND restart_handoff_test)
