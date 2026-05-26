enable_testing()
enable_language(C)

cmake_policy(SET CMP0221 OLD)

file(WRITE "${CMAKE_CURRENT_BINARY_DIR}/cmp0221-old.c"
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
  "  fputs(\"old\\n\", f);\n"
  "  fclose(f);\n"
  "  return 0;\n"
  "}\n")

add_executable(cmp0221_old
  "${CMAKE_CURRENT_BINARY_DIR}/cmp0221-old.c")

add_test(NAME cmp0221_old
  COMMAND cmp0221_old "${CMAKE_CURRENT_BINARY_DIR}/ran.txt")
