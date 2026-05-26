enable_testing()

cmake_policy(SET CMP0220 OLD)

add_test(NAME cmp0220_old
  COMMAND "${CMAKE_COMMAND}" -E true)
