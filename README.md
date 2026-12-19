# rubik_2^3

A C++ program that computes, by brute force, every position of the Pocket
Rubik's cube (2×2×2) and a shortest sequence of moves that reaches it. It can
also find a shortest solution of the cube you have in your hands.

It started in 2007 as a hobby and a first personal project in C++: to find the
shortest solution of the Rubik's cube, restricted to the pocket size so that a
personal computer could handle it. As it is a brute force calculation with
integers, it was later turned into a single-core CPU benchmark that takes a few
minutes: see [Benchmark Rubik_2^3](https://github.com/alelorca/benchmark_rubik_2-3),
a separate project in Perl that uses this program to estimate HEPSPEC06 results.

## Highlights

- The cube has 7! · 3⁶ = **3,674,160 positions**, and the program finds them all.
- **Any position can be solved in 14 quarter turns or fewer**, or in 11 moves if
  a half turn counts as one. Some positions do need that many.
- **Turning the faces in only one direction is enough** to reach every position,
  in at most 19 moves.
- A method that always finds a shortest solution is known as
  [God's algorithm](https://en.wikipedia.org/wiki/God%27s_algorithm), and the most
  moves it ever needs as God's number. For this cube, the program provides both.
- Up to rotations around a fixed corner there are only **1,224,828 different
  positions**.

| Option | Allowed moves | Most moves needed | Positions per level |
|---|---|---:|---|
| `-s` | quarter turns, one direction | 19 | [A152169](https://oeis.org/A152169), computed with this program |
| `-q` | quarter turns, both directions | 14 | [A079762](https://oeis.org/A079762), confirmed by this program |
| `-f` | quarter and half turns | 11 | [A079761](https://oeis.org/A079761), confirmed by this program |

<details>
<summary>Number of positions at each level</summary>

| Moves | `-s` | `-q` | `-f` |
|---:|---:|---:|---:|
| 0 | 1 | 1 | 1 |
| 1 | 3 | 6 | 9 |
| 2 | 9 | 27 | 54 |
| 3 | 27 | 120 | 321 |
| 4 | 78 | 534 | 1,847 |
| 5 | 216 | 2,256 | 9,992 |
| 6 | 583 | 8,969 | 50,136 |
| 7 | 1,546 | 33,058 | 227,536 |
| 8 | 4,035 | 114,149 | 870,072 |
| 9 | 10,320 | 360,508 | 1,887,748 |
| 10 | 25,824 | 930,588 | 623,800 |
| 11 | 62,832 | 1,350,852 | 2,644 |
| 12 | 146,322 | 782,536 |  |
| 13 | 321,876 | 90,280 |  |
| 14 | 635,632 | 276 |  |
| 15 | 988,788 |  |  |
| 16 | 958,176 |  |  |
| 17 | 450,280 |  |  |
| 18 | 66,420 |  |  |
| 19 | 1,192 |  |  |
| **Total** | **3,674,160** | **3,674,160** | **3,674,160** |

</details>

## Quick start

You need `make` and `g++`.

```bash
git clone https://github.com/alelorca/rubik_2-3.git
cd rubik_2-3
make
make check            # quick tests, a few seconds
./rubik_2^3 -q 3      # all positions up to 3 quarter turns away
./rubik_2^3 --solve "(aiq)(bcrhwfoxgvdstnlkjp)"    # solve one position
```

`make check-full` also runs the search through every level, which takes a few
minutes.

The program is linked statically. On some systems the static libraries are
separate packages (in Fedora: `glibc-static` and `libstdc++-static`). If you
don't have them, remove `--static` from `CXXFLAGS` in the `Makefile`.

## Usage

```
./rubik_2^3 [-s NUM | -q NUM | -f NUM] [-e] [-o [FILE] | -c] [-d] [-h]
./rubik_2^3 --solve POSITION [-s | -q | -f]
```

| Option | Meaning |
|---|---|
| `-s NUM` | single-direction quarter turns: `+X` `+Y` `+Z` |
| `-q NUM` | quarter turns in both directions: the above and `-X` `-Y` `-Z` |
| `-f NUM` | full turns: the above and the half turns `:X` `:Y` `:Z` |
| `-e` | print only one position of each class of [equivalent positions](#equivalent-positions) |
| `-o`, `--outputfile [FILE]` | write the table to `FILE`, replacing its contents; the default name is like `style-q_level-3.dat` |
| `-c`, `--count-only` | do not print the table, only count |
| `-d`, `--debug` | print progress information (very long) |
| `-h`, `--help` | show a short help |
| `--solve POSITION` | find a shortest solution of one position, see [Solving your own cube](#solving-your-own-cube) |

`NUM` is the number of moves (levels) to compute. A negative `NUM` computes
every level, and so does running the program without `-s`, `-q` or `-f`, which
uses `-q`.

```bash
./rubik_2^3 -c -f 6            # only count, up to 6 full turns
./rubik_2^3 -q 5 -o out.dat    # write the table to out.dat
./rubik_2^3 -e -q 3            # one position of each class, up to 3 turns
```

**Start with `-c` or a small `NUM`.** On a desktop computer from 2015, computing
every level took between 1 and 3 minutes and up to about 400 MB of memory. The
whole table takes about 364 MB.

## Reading the output

Each position is one line (some blanks were removed here):

```
#Operation Turn_sequence Family   Turn_id Cycle_notation
       139 +Z-Y+X        3*18   214861562 (aiq)(bcrhwfoxgvdstnlkjp)
```

| Column | Meaning |
|---|---|
| `#Operation` | the sequence written as a number; it depends on `-s`, `-q` or `-f` |
| `Turn_sequence` | a shortest sequence that reaches the position from the solved cube, **read from right to left** |
| `Family` | lengths of the cycles: `3*18` is one cycle of 3 stickers and one of 18, and `4^3` is three cycles of 4 |
| `Turn_id` | a number that identifies the position, the same for `-s`, `-q` and `-f` |
| `Cycle_notation` | where each sticker goes: in `(aiq)`, *a* goes to the place of *i*, *i* to that of *q* and *q* to that of *a* |

The solved cube is `E`. Its family and cycles are empty, because no sticker
moves. Every run ends with a summary of how many positions each family has.

### Moves

<img src="documentation/notation.svg" alt="Names of the stickers and of the faces X, Y and Z" align="right" width="274">

Hold the cube with X on the left, Y in front and Z on top. The corner at the
back, bottom right (*emu*) never moves. Looking straight at a face, `+` turns it
anticlockwise and `-` clockwise. In the usual notation:

| | X (left) | Y (front) | Z (top) |
|:---:|:---:|:---:|:---:|
| `+` | L' | F' | U' |
| `-` | L | F | U |
| `:` | L2 | F2 | U2 |

So `+Z-Y+X` means L', then F, then U'.

**To solve a position**, read its sequence from left to right and swap `+` and
`-`. For `+Z-Y+X` that is `-Z`, `+Y`, `-X`: U, then F', then L.

<br clear="right">

### Solving your own cube

Follow the stickers of your cube to write its cycles, as in the last column of
the table, and give them to `--solve`:

```
$ ./rubik_2^3 --solve "(aiq)(bcrhwfoxgvdstnlkjp)"
Position: (aiq)(bcrhwfoxgvdstnlkjp)
Shortest solution: 3 quarter turns
   1. -Z  U
   2. +Y  F'
   3. -X  L
Turn_sequence (from right to left): -X+Y-Z
```

Do the moves in the order of the list. There may be other solutions of the same
length, but **none is shorter**. Add `-f` to count half turns as one move, or `-s`
to turn in one direction only. Positions that cannot be solved by turning the
faces are rejected.

The [tutorial](documentation/tutorial.tex) explains step by step how to get the
cycles from the colors.

## Equivalent positions

Rotating the whole cube around its fixed corner takes X to Y, Y to Z and Z to X.
Positions that differ only by such a rotation need the same number of moves, so
`-e` prints only one of them: `+X` also stands for `+Y` and `+Z`. A full run then
takes about half the time and two thirds of the memory.

## How it works

The program explores the positions level by level (a breadth-first search). It
starts from the solved cube, applies every allowed turn to the positions of the
last level, and keeps those not seen before. As the levels are visited in order,
the first sequence found for a position is always one of the shortest.

`--solve` does not need the table. It searches level by level from both ends, the
given position and the solved cube, until they meet. This takes less than a
second, and the first meeting gives a shortest solution.

## Tutorial

The [tutorial](documentation/tutorial.tex) has the complete notation, a worked
example, the steps to solve a real cube and the details of the results. You can
download it as a PDF from the
[releases](https://github.com/alelorca/rubik_2-3/releases), or build it from the
LaTeX source (`ps2pdf` is part of Ghostscript):

```bash
cd documentation
latex tutorial.tex
latex tutorial.tex
dvips -o tutorial.ps tutorial.dvi
ps2pdf tutorial.ps
```

## License

rubik_2^3 version 1.0.1 (see the [changes](CHANGELOG.md)). Copyright (C) 2007-2026 Alejandro Lorca
<alelorca@yahoo.es>

rubik_2^3 is free software: you can redistribute it and/or modify it under the
terms of the GNU General Public License as published by the Free Software
Foundation, either version 3 of the License, or (at your option) any later
version.

rubik_2^3 is distributed in the hope that it will be useful, but WITHOUT ANY
WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS FOR A
PARTICULAR PURPOSE. See the [GNU General Public License](LICENSE) for more
details.
