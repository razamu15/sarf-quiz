# Fixtures

What the JS prototype gives for something SarfQuiz also does, dumped to a file so
the Swift tests can check they give the same.

- **Each file is named after what it dumps**: for example, the word pool of each
  standard plan would be `plan-pools.json`.
- **Each file is written by a script in `web-prototype/tools/`**, never by hand.
  The script's header names the file it writes. To change a fixture, change the
  JS or the script and run it again.
- **A test reads one by name** with `Fixture.data(named:)`, which fails the test
  when the file is not here.

The whole folder is copied into the test bundle as it is, this file included.
