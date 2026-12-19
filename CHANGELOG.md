# Changes

## 1.0.1 (19 December 2026)

- The program compiles without warnings on recent versions of `g++`.
- The copyright years are up to date.

The program works exactly as in 1.0, with the same output and speed.

## 1.0 (19 December 2026)

### New
- `--solve` finds a shortest solution of a given position, for quarter turns, full
  turns or turns in a single direction. No shorter solution exists.
- `-e`, which prints one position of each class of equivalent positions, is now
  documented and tested.
- `make check` and `make check-full` run automatic tests.
- New README, and a complete tutorial with a worked example, the results at each
  level and references to the OEIS sequences A079761, A079762 and A152169.

### Fixed
- Complete runs of `-q` and `-f` that print or save the table no longer stop with
  a "padding size" error. The operation numbers overflowed at the last levels.
- A missing or wrong number after `-s`, `-q` or `-f` gives an error, instead of a
  crash or a wrong run.
- An output file that cannot be written gives an error, instead of being ignored.

### Compatibility
- The first column of the table, `#Operation`, is one character wider.
- The output of `-c` and its speed have not changed, so the results of
  [Benchmark Rubik_2^3](https://github.com/alelorca/benchmark_rubik_2-3) are still
  comparable.

## 0.9 (10 July 2008)

- Version of the original program.
