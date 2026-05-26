add-test-target-dependencies
----------------------------

* The :command:`add_test(NAME)` command gained policy :policy:`CMP0221`, which
  makes generated test build targets depend on executable targets named by test
  commands.
