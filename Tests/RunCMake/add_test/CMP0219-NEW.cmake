enable_language(C)
enable_testing()

cmake_policy(SET CMP0219 NEW)

file(MAKE_DIRECTORY "${CMAKE_CURRENT_BINARY_DIR}/work-dir")
file(WRITE "${CMAKE_CURRENT_BINARY_DIR}/cmp0219-new.c"
  "#include <stdio.h>\n"
  "int main(void)\n"
  "{\n"
  "  FILE* f = fopen(\"cmp0219-ran.txt\", \"w\");\n"
  "  if (!f) {\n"
  "    return 1;\n"
  "  }\n"
  "  fputs(\"v1\\n\", f);\n"
  "  fclose(f);\n"
  "  return 0;\n"
  "}\n")

add_executable(cmp0219_new "${CMAKE_CURRENT_BINARY_DIR}/cmp0219-new.c")

file(MAKE_DIRECTORY "${CMAKE_CURRENT_BINARY_DIR}/test-subdir")
file(WRITE "${CMAKE_CURRENT_BINARY_DIR}/test-subdir/CMakeLists.txt"
  "add_test(NAME cmp0219_new COMMAND cmp0219_new)\n"
  "set_tests_properties(cmp0219_new PROPERTIES\n"
  "  WORKING_DIRECTORY \"${CMAKE_CURRENT_BINARY_DIR}/work-dir\")\n"
  "add_test(NAME cmp0219_non_target\n"
  "  COMMAND \"${CMAKE_COMMAND}\" -E echo \"non-target\")\n")
add_subdirectory("${CMAKE_CURRENT_BINARY_DIR}/test-subdir"
  "${CMAKE_CURRENT_BINARY_DIR}/test-subdir-build")
