enable_testing()

cmake_policy(SET CMP0220 NEW)
cmake_policy(SET CMP0110 NEW)

file(MAKE_DIRECTORY "${CMAKE_CURRENT_BINARY_DIR}/ran")

add_test(NAME alpha
  COMMAND "${CMAKE_COMMAND}" -E touch
          "${CMAKE_CURRENT_BINARY_DIR}/ran/alpha.txt")

add_test(NAME beta
  COMMAND "${CMAKE_COMMAND}" -E touch
          "${CMAKE_CURRENT_BINARY_DIR}/ran/beta.txt")

add_test(NAME "name with [brackets]"
  COMMAND "${CMAKE_COMMAND}" -E touch
          "${CMAKE_CURRENT_BINARY_DIR}/ran/invalid.txt")

add_test(NAME duplicate
  COMMAND "${CMAKE_COMMAND}" -E touch
          "${CMAKE_CURRENT_BINARY_DIR}/ran/root-duplicate.txt")

add_test(old_style "${CMAKE_COMMAND}" -E touch
  "${CMAKE_CURRENT_BINARY_DIR}/ran/old-style.txt")

file(MAKE_DIRECTORY "${CMAKE_CURRENT_BINARY_DIR}/sub")
file(WRITE "${CMAKE_CURRENT_BINARY_DIR}/sub/CMakeLists.txt"
  "add_test(NAME duplicate\n"
  "  COMMAND \"${CMAKE_COMMAND}\" -E touch\n"
  "          \"${CMAKE_CURRENT_BINARY_DIR}/ran/sub-duplicate.txt\")\n")
add_subdirectory("${CMAKE_CURRENT_BINARY_DIR}/sub"
  "${CMAKE_CURRENT_BINARY_DIR}/sub-build")
