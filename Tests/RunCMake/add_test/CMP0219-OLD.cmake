enable_language(C)
enable_testing()

cmake_policy(SET CMP0219 OLD)

file(WRITE "${CMAKE_CURRENT_BINARY_DIR}/cmp0219-old.c"
  "int main(void)\n"
  "{\n"
  "  return 0;\n"
  "}\n")

add_executable(cmp0219_old "${CMAKE_CURRENT_BINARY_DIR}/cmp0219-old.c")
add_test(NAME cmp0219_old COMMAND cmp0219_old)
