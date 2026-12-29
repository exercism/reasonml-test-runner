# Exercism ReasonML Test Runner

The Docker image to automatically run tests on ReasonML solutions submitted to [Exercism].

The runner uses Reason 3.17.2, Dune, and Melange to compile files from the submission's
`src/` and `__tests__/` directories, then runs the compiled tests with Jest.
The runner supplies the Melange build configuration and dependencies.
Submissions with a `bsconfig.json` use BuckleScript 9.0.2 and that configuration.
A `dune-project` selects Melange when both files are present. Both compilers
emit CommonJS, and the runner uses the same Jest installation for both.

Melange exercise code and tests must use Melange-compatible APIs. For example,
`Js.String.split` takes a labeled separator (`~sep`), and
`Js.Array.join(~sep, array)` replaces BuckleScript's `Js.Array.joinWith`.

## Run the test runner

For local runs, install Node.js, Bash, jq, and opam. In the runner's checkout,
set up the compiler and test dependencies:

```sh
opam switch create . ocaml-base-compiler.4.14.2
opam install dune melange.7.0.1-414 reason.3.17.2 melange-jest.0.2.0
eval "$(opam env)"
npm ci
```

To run the tests of an arbitrary exercise, do the following:

1. Open a terminal in the project's root
2. Run `./bin/run.sh <exercise-slug> <solution-dir> <output-dir>`

Once the test runner has finished, its results will be written to `<output-dir>/results.json`.

## Run the test runner on an exercise using Docker

_This script is provided for testing purposes, as it mimics how test runners run in Exercism's production environment._

To run the tests of an arbitrary exercise using the Docker image, do the following:

1. Open a terminal in the project's root
2. Run `./bin/run-in-docker.sh <exercise-slug> <solution-dir> <output-dir>`

Once the test runner has finished, its results will be written to `<output-dir>/results.json`.

## Run the tests

To run the tests to verify the behavior of the test runner, do the following:

1. Open a terminal in the project's root
2. Run `./bin/run-tests.sh`

These are [golden tests][golden] that compare the generated `results.json` against `tests/<test-name>/expected_results.json`. The generated files are discarded.

When a change intentionally affects the output, update the corresponding `expected_results.json` file.

## Run the tests using Docker

_This script is provided for testing purposes, as it mimics how test runners run in Exercism's production environment._

To run the tests to verify the behavior of the test runner using the Docker image, do the following:

1. Open a terminal in the project's root
2. Run `./bin/run-tests-in-docker.sh`

The Docker harness runs the same golden tests with networking disabled.

[test-runners]: https://github.com/exercism/docs/tree/main/building/tooling/test-runners
[golden]: https://ro-che.info/articles/2017-12-04-golden-tests
[exercism]: https://exercism.io
