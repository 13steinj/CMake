include(RunCMake)

set(ENV{CTEST_OUTPUT_ON_FAILURE} 1)

function(runcmake_test_will_run out test)
  if(DEFINED ENV{RunCMake_TEST_FILTER})
    set(test_and_variant "${test}${RunCMake_TEST_VARIANT_DESCRIPTION}")
    if(NOT test_and_variant MATCHES "$ENV{RunCMake_TEST_FILTER}")
      set("${out}" FALSE PARENT_SCOPE)
      return()
    endif()
  endif()
  set("${out}" TRUE PARENT_SCOPE)
endfunction()

function(run_case CASE_NAME)
  set(RunCMake_TEST_BINARY_DIR ${RunCMake_BINARY_DIR}/CMP0110-${CASE_NAME}-build)
  run_cmake(CMP0110-${CASE_NAME})
  # Run ctest on the generated CTestTestfile.cmake.
  set(RunCMake_TEST_NO_CLEAN 1)
  run_cmake_command(CMP0110-${CASE_NAME}-ctest ${CMAKE_CTEST_COMMAND} -C Debug)
endfunction()

set(cases
  AlphaNumeric
  ValidSpecialChars
  OtherSpecialChars
  EscapedSpecialChars
  Space
  LeadingAndTrailingWhitespace
  Semicolon
  Quote
  BracketArgument
  )

if(RunCMake_GENERATOR_IS_MULTI_CONFIG)
  list(APPEND cases FormerInvalidSpecialCharsMC)
else()
  list(APPEND cases FormerInvalidSpecialChars)
endif()

foreach(case IN LISTS cases)
  run_case(WARN-${case})
  run_case(OLD-${case})
  run_case(NEW-${case})
endforeach()

block()
  set(RunCMake_TEST_BINARY_DIR ${RunCMake_BINARY_DIR}/EmptyArgument-build)
  run_cmake(EmptyArgument)
  # Run ctest on the generated CTestTestfile.cmake.
  set(RunCMake_TEST_NO_CLEAN 1)
  run_cmake_command(EmptyArgument-ctest ${CMAKE_CTEST_COMMAND} -C Debug)
endblock()

set(RunCMake_TEST_OPTIONS "-DCMAKE_TEST_LAUNCHER=${PSEUDO_EMULATOR}")
run_cmake(TestLauncherProperty)
block()
  set(RunCMake_TEST_BINARY_DIR ${RunCMake_BINARY_DIR}/TestLauncher-build)

  run_cmake(TestLauncher)
  unset(RunCMake_TEST_OPTIONS)

  set(RunCMake_TEST_NO_CLEAN 1)
  set(RunCMake_TEST_OUTPUT_MERGE 1)
  run_cmake_command(TestLauncher-build ${CMAKE_COMMAND} --build . --config Debug)
  unset(RunCMake_TEST_OUTPUT_MERGE)

  run_cmake_command(TestLauncher-test ${CMAKE_CTEST_COMMAND} -C Debug -V)
endblock()
unset(RunCMake_TEST_OPTIONS)

function(write_cmp0219_new_source version)
  file(WRITE "${RunCMake_TEST_BINARY_DIR}/cmp0219-new.c"
    "#include <stdio.h>\n"
    "int main(void)\n"
    "{\n"
    "  FILE* f = fopen(\"cmp0219-ran.txt\", \"w\");\n"
    "  if (!f) {\n"
    "    return 1;\n"
    "  }\n"
    "  fputs(\"${version}\\n\", f);\n"
    "  fclose(f);\n"
    "  return 0;\n"
    "}\n")
endfunction()

block()
  set(RunCMake_TEST_BINARY_DIR ${RunCMake_BINARY_DIR}/CMP0219-OLD-build)
  run_cmake(CMP0219-OLD)

  set(RunCMake_TEST_NO_CLEAN 1)
  set(RunCMake_TEST_EXPECT_RESULT 8)
  set(RunCMake_TEST_EXPECT_stderr ".*Unable to find executable:.*cmp0219_old.*")
  run_cmake_command(CMP0219-OLD-ctest ${CMAKE_CTEST_COMMAND} -C Debug)
endblock()

block()
  set(RunCMake_TEST_BINARY_DIR ${RunCMake_BINARY_DIR}/CMP0219-NEW-build)
  run_cmake(CMP0219-NEW)
  runcmake_test_will_run(run_cmp0219_new CMP0219-NEW)

  if(run_cmp0219_new)
    set(testfile
      "${RunCMake_TEST_BINARY_DIR}/test-subdir-build/CTestTestfile.cmake")
    file(READ "${testfile}" testfile_contents)
    string(REGEX MATCHALL "--build-and-test" build_and_test_matches
      "${testfile_contents}")
    list(LENGTH build_and_test_matches build_and_test_count)
    if(NOT build_and_test_count EQUAL 1)
      message(SEND_ERROR
        "Expected one generated --build-and-test wrapper, got "
        "${build_and_test_count} in:\n${testfile_contents}")
    endif()
  endif()

  set(RunCMake_TEST_NO_CLEAN 1)
  set(RunCMake_TEST_EXPECT_stderr ".*")
  run_cmake_command(CMP0219-NEW-ctest ${CMAKE_CTEST_COMMAND} -C Debug -V)

  if(run_cmp0219_new)
    set(ran_file "${RunCMake_TEST_BINARY_DIR}/work-dir/cmp0219-ran.txt")
    file(READ "${ran_file}" ran_content)
    if(NOT ran_content STREQUAL "v1\n")
      message(SEND_ERROR
        "Expected cmp0219_new to run in its WORKING_DIRECTORY with v1, got:\n"
        "${ran_content}")
    endif()
  endif()

  if(run_cmp0219_new)
    write_cmp0219_new_source(v2)
    run_cmake_command(CMP0219-NEW-stale ${CMAKE_CTEST_COMMAND} -C Debug -V)

    file(READ "${ran_file}" ran_content)
    if(NOT ran_content STREQUAL "v2\n")
      message(SEND_ERROR
        "Expected direct ctest to rebuild stale cmp0219_new, got:\n"
        "${ran_content}")
    endif()
  endif()
endblock()

function(cmp0220_test_id out binary_dir name)
  string(SHA256 id "${binary_dir}\n${name}")
  set("${out}" "${id}" PARENT_SCOPE)
endfunction()

function(cmp0220_test_target out binary_dir name needs_hash)
  string(REGEX REPLACE "[^A-Za-z0-9_.+-]" "_" target "test.${name}")
  if(needs_hash)
    cmp0220_test_id(id "${binary_dir}" "${name}")
    string(SUBSTRING "${id}" 0 12 short_id)
    string(APPEND target ".${short_id}")
  endif()
  set("${out}" "${target}" PARENT_SCOPE)
endfunction()

function(cmp0220_assert_exists path)
  if(NOT EXISTS "${path}")
    message(SEND_ERROR "Expected file to exist:\n  ${path}")
  endif()
endfunction()

function(cmp0220_assert_not_exists path)
  if(EXISTS "${path}")
    message(SEND_ERROR "Expected file not to exist:\n  ${path}")
  endif()
endfunction()

block()
  set(RunCMake_TEST_BINARY_DIR ${RunCMake_BINARY_DIR}/CMP0220-OLD-build)
  run_cmake(CMP0220-OLD)

  set(RunCMake_TEST_NO_CLEAN 1)
  set(RunCMake_TEST_EXPECT_RESULT "[1-9][0-9]*")
  set(RunCMake_TEST_EXPECT_stderr ".*")
  run_cmake_command(CMP0220-OLD-build-target
    ${CMAKE_COMMAND} --build . --target test.cmp0220_old --config Debug)
endblock()

block()
  set(RunCMake_TEST_BINARY_DIR ${RunCMake_BINARY_DIR}/CMP0220-NEW-build)
  run_cmake(CMP0220-NEW)
  runcmake_test_will_run(run_cmp0220_new CMP0220-NEW)

  if(run_cmp0220_new)
    set(ran_dir "${RunCMake_TEST_BINARY_DIR}/ran")
    set(alpha "${ran_dir}/alpha.txt")
    set(beta "${ran_dir}/beta.txt")
    set(invalid "${ran_dir}/invalid.txt")
    set(root_duplicate "${ran_dir}/root-duplicate.txt")
    set(sub_duplicate "${ran_dir}/sub-duplicate.txt")
    set(old_style "${ran_dir}/old-style.txt")
  endif()

  set(RunCMake_TEST_NO_CLEAN 1)
  run_cmake_command(CMP0220-NEW-alpha
    ${CMAKE_COMMAND} --build . --target test.alpha --config Debug)
  if(run_cmp0220_new)
    cmp0220_assert_exists("${alpha}")
    cmp0220_assert_not_exists("${beta}")
    cmp0220_assert_not_exists("${invalid}")
    cmp0220_assert_not_exists("${root_duplicate}")
    cmp0220_assert_not_exists("${sub_duplicate}")
    cmp0220_assert_not_exists("${old_style}")
  endif()

  run_cmake_command(CMP0220-NEW-duplicate-root
    ${CMAKE_COMMAND} --build . --target test.duplicate --config Debug)
  if(run_cmp0220_new)
    cmp0220_assert_exists("${root_duplicate}")
    cmp0220_assert_not_exists("${sub_duplicate}")
  endif()

  cmp0220_test_target(sub_duplicate_target
    "${RunCMake_TEST_BINARY_DIR}/sub-build" "duplicate" TRUE)
  run_cmake_command(CMP0220-NEW-duplicate-sub
    ${CMAKE_COMMAND} --build . --target "${sub_duplicate_target}" --config Debug)
  if(run_cmp0220_new)
    cmp0220_assert_exists("${sub_duplicate}")
  endif()

  cmp0220_test_target(invalid_target
    "${RunCMake_TEST_BINARY_DIR}" "name with [brackets]" TRUE)
  run_cmake_command(CMP0220-NEW-invalid-name
    ${CMAKE_COMMAND} --build . --target "${invalid_target}" --config Debug)
  if(run_cmp0220_new)
    cmp0220_assert_exists("${invalid}")
  endif()

  set(RunCMake_TEST_EXPECT_RESULT "[1-9][0-9]*")
  set(RunCMake_TEST_EXPECT_stderr ".*")
  run_cmake_command(CMP0220-NEW-old-style
    ${CMAKE_COMMAND} --build . --target test.old_style --config Debug)
  if(run_cmp0220_new)
    cmp0220_assert_not_exists("${old_style}")
  endif()
endblock()
