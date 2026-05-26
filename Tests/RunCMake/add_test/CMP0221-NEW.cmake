enable_testing()
enable_language(C)

cmake_policy(SET CMP0219 OLD)
cmake_policy(SET CMP0220 NEW)
cmake_policy(SET CMP0221 NEW)

file(MAKE_DIRECTORY "${CMAKE_CURRENT_BINARY_DIR}/ran")

file(WRITE "${CMAKE_CURRENT_BINARY_DIR}/cmp0221-global.c"
  "#include <stdio.h>\n"
  "int main(int argc, char** argv)\n"
  "{\n"
  "  if (argc < 2) {\n"
  "    return 1;\n"
  "  }\n"
  "  FILE* f = fopen(argv[1], \"w\");\n"
  "  if (!f) {\n"
  "    return 1;\n"
  "  }\n"
  "  fputs(\"global-v1\\n\", f);\n"
  "  fclose(f);\n"
  "  return 0;\n"
  "}\n")
file(WRITE "${CMAKE_CURRENT_BINARY_DIR}/cmp0221-single.c"
  "#include <stdio.h>\n"
  "int main(int argc, char** argv)\n"
  "{\n"
  "  if (argc < 2) {\n"
  "    return 1;\n"
  "  }\n"
  "  FILE* f = fopen(argv[1], \"w\");\n"
  "  if (!f) {\n"
  "    return 1;\n"
  "  }\n"
  "  fputs(\"single-v1\\n\", f);\n"
  "  fclose(f);\n"
  "  return 0;\n"
  "}\n")

add_executable(cmp0221_global
  "${CMAKE_CURRENT_BINARY_DIR}/cmp0221-global.c")
add_executable(cmp0221_single
  "${CMAKE_CURRENT_BINARY_DIR}/cmp0221-single.c")

add_test(NAME cmp0221_global
  COMMAND cmp0221_global "${CMAKE_CURRENT_BINARY_DIR}/ran/global.txt")
add_test(NAME cmp0221_single
  COMMAND cmp0221_single "${CMAKE_CURRENT_BINARY_DIR}/ran/single.txt")
add_test(NAME cmp0221_no_target
  COMMAND "${CMAKE_COMMAND}" -E touch
          "${CMAKE_CURRENT_BINARY_DIR}/ran/no-target.txt")
