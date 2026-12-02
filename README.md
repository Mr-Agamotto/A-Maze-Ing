*This project has been created as part of the 42 curriculum by riccastr, mpinto-d.*

# A-Maze-ing

## Description

A-Maze-ing is a maze generator written in Python. It reads a configuration file, generates a random maze and draws it in the terminal. The maze always contains a "42" made of fully closed cells, and every other cell can be reached.

There are two kinds of maze:

- **Perfect** (`PERFECT=True`): exactly one path between any two cells, so one single path from the entry to the exit.
- **Pac-Man board** (`PERFECT=False`): the whole board is connected, it has many loops so there is always more than one route, and dead ends are removed.

The maze is also written to an output file, one hexadecimal digit per cell (each bit is a wall), followed by the entry, the exit and the shortest path as a string of `N`, `E`, `S`, `W`.

The generator itself is a separate package, `mazegen`, so it can be installed with pip and reused in other projects.

## Instructions

You need Python 3.10 or later and `make`. The program only uses the standard library.

```bash
make install   # creates .venv and installs flake8, mypy and build
make run       # runs: python a_maze_ing.py config.txt
```

You can also run it without make:

```bash
python3 a_maze_ing.py config.txt
```

To use another configuration file: `make run CONFIG=my_config.txt`.

## Configuration file

One `KEY=VALUE` per line. Lines starting with `#` are comments and empty lines are ignored. Spaces around the key and the value are ignored, keys are not case sensitive, and the same key can't appear twice. Unknown keys are ignored.

```
WIDTH=30
HEIGHT=15
ENTRY=0,0
EXIT=29,1
OUTPUT_FILE=maze.txt
PERFECT=false
SEED=
```

| Key | Mandatory | Value |
|---|---|---|
| `WIDTH` | yes | number of columns, integer, at least 3 |
| `HEIGHT` | yes | number of rows, integer, at least 3. `WIDTH × HEIGHT` can't be more than 50000 |
| `ENTRY` | yes | entry cell as `x,y` |
| `EXIT` | yes | exit cell as `x,y`, different from `ENTRY` |
| `OUTPUT_FILE` | yes | file where the maze is written, can't be empty |
| `PERFECT` | yes | `True` or `False` (any case) |
| `SEED` | no | any text. The same seed always gives the same maze. If it's empty or missing, every run gives a different maze |

Coordinates start at `0,0` in the top left corner. `x` is the column and `y` is the row. `ENTRY` and `EXIT` must be inside the maze and can't be on a cell of the "42".

The "42" needs a maze of at least 13×9. In a smaller maze it is not drawn and the program prints a warning.

If something in the file is wrong (missing key, line without `=`, letters instead of numbers, bad boolean, bad coordinates, coordinates outside the maze...), the program prints an error message saying what is wrong and exits.

## Maze generation algorithm

### The algorithm

We use the **recursive backtracker**, which is a randomized depth-first search. We wrote it with a list used as a stack instead of real recursion.

1. Before carving anything, the cells of the "42" are closed on all *This project has been created as part of the 42 curriculum by riccastr, mpinto-d.*

# A-Maze-ing

## Description

A-Maze-ing is a maze generator written in Python. It reads a configuration file, generates a random maze and draws it in the terminal. The maze always contains a "42" made of fully closed cells, and every other cell can be reached.

There are two kinds of maze:

- **Perfect** (`PERFECT=True`): exactly one path between any two cells, so one single path from the entry to the exit.
- **Pac-Man board** (`PERFECT=False`): the whole board is connected, it has many loops so there is always more than one route, and dead ends are removed.

The maze is also written to an output file, one hexadecimal digit per cell (each bit is a wall), followed by the entry, the exit and the shortest path as a string of `N`, `E`, `S`, `W`.

The generator itself is a separate package, `mazegen`, so it can be installed with pip and reused in other projects.

## Instructions

You need Python 3.10 or later and `make`. The program only uses the standard library.

```bash
make install   # creates .venv and installs flake8, mypy and build
make run       # runs: python a_maze_ing.py config.txt
```

You can also run it without make:

```bash
python3 a_maze_ing.py config.txt
```

To use another configuration file: `make run CONFIG=my_config.txt`.

## Configuration file

One `KEY=VALUE` per line. Lines starting with `#` are comments and empty lines are ignored. Spaces around the key and the value are ignored, keys are not case sensitive, and the same key can't appear twice. Unknown keys are ignored.

```
WIDTH=30
HEIGHT=15
ENTRY=0,0
EXIT=29,1
OUTPUT_FILE=maze.txt
PERFECT=false
SEED=
```

| Key | Mandatory | Value |
|---|---|---|
| `WIDTH` | yes | number of columns, integer, at least 3 |
| `HEIGHT` | yes | number of rows, integer, at least 3. `WIDTH × HEIGHT` can't be more than 50000 |
| `ENTRY` | yes | entry cell as `x,y` |
| `EXIT` | yes | exit cell as `x,y`, different from `ENTRY` |
| `OUTPUT_FILE` | yes | file where the maze is written, can't be empty |
| `PERFECT` | yes | `True` or `False` (any case) |
| `SEED` | no | any text. The same seed always gives the same maze. If it's empty or missing, every run gives a different maze |

Coordinates start at `0,0` in the top left corner. `x` is the column and `y` is the row. `ENTRY` and `EXIT` must be inside the maze and can't be on a cell of the "42".

The "42" needs a maze of at least 13×9. In a smaller maze it is not drawn and the program prints a warning.

If something in the file is wrong (missing key, line without `=`, letters instead of numbers, bad boolean, bad coordinates, coordinates outside the maze...), the program prints an error message saying what is wrong and exits.

## Maze generation algorithm

### The algorithm

We use the **recursive backtracker**, which is a randomized depth-first search. We wrote it with a list used as a stack instead of real recursion.

1. Before carving anything, the cells of the "42" are closed on all four sides and marked so the algorithm never enters them.
2. Start at the entry and push it on the stack.
3. Look at the cell on top of the stack and list its neighbours that are inside the maze, not part of the 42 and not visited yet.
4. If there are none, pop the cell (backtrack). Otherwise pick one at random, remove the wall between the two cells on both sides, mark it as visited and push it.
5. Repeat until the stack is empty.

Every carve connects one new cell, so the result is a spanning tree: exactly one path between any two cells. That is the perfect maze.

Before removing any wall we check every 3×3 square that contains both cells. If the square would have no wall inside, the wall stays. This is how we make sure there is never a 3×3 open area.

When `PERFECT=False` we keep going from the perfect maze:

- **Loops:** we shuffle the list of all internal walls and remove `WIDTH × HEIGHT // 25` of them (at least 2), skipping any that would create a 3×3 open area. Each removed wall adds a loop, so there are always several independent routes.
- **Dead ends:** two passes over the cells that have three walls. Each one gets one more wall removed towards a random neighbour, again with the 3×3 check.

The shortest path is found with a breadth-first search from the entry.

### Why this algorithm

- It gives a perfect maze directly, so `PERFECT=True` needs nothing more.
- It is simple to write and easy to explain step by step.
- Keeping the 42 out is easy: those cells are just never added to the stack.
- With the stack instead of recursion it works on big mazes without hitting Python's recursion limit.
- All the random choices go through one `random.Random(seed)`, so the same seed always rebuilds the same maze.

## Reusable module

The reusable part is the `mazegen` package: the `Maze` class in `mazegen/maze.py` and the `Cell` class in `mazegen/cell.py`. `a_maze_ing.py` and `ops.py` are only the program around it.

To build the package again from the sources (after `make install`):

```bash
.venv/bin/python -m build --outdir .
```

This creates `mazegen-1.0.0-py3-none-any.whl` and `mazegen-1.0.0.tar.gz` at the root of the repository. Install it with:

```bash
pip install mazegen-1.0.0-py3-none-any.whl
```

### Basic example

```python
from mazegen import Maze

maze = Maze(
    width=20,
    height=15,
    entry_coords=(0, 0),
    exit_coords=(19, 14),
    output_filename="maze.txt",
    is_perfect_maze=True,
    seed="42",
)
maze.generate()

print(maze.shortest_path_directions())  # "SSSENNENESSSENEESENE..."
```

### Parameters

| Parameter | Type | Meaning |
|---|---|---|
| `width`, `height` | `int` | size in cells, at least 3 each |
| `entry_coords`, `exit_coords` | `tuple[int, int]` | `(x, y)` of the entry and the exit |
| `output_filename` | `str` | file used by `write_to_file()` |
| `is_perfect_maze` | `bool` | `True` for one single path, `False` for the board with loops |
| `seed` | `int`, `str` or `None` | same seed gives the same maze, `None` gives a random one |

### Accessing the maze and the solution

- `maze.cell(x, y)` (or `maze.grid[x][y]`) returns a `Cell`.
- `cell.walls` is a dict like `{"N": True, "E": True, "S": False, "W": True}`, where `True` means the wall is closed.
- `cell.is_stamped` is `True` for the cells of the 42.
- `maze.shortest_path_directions()` returns the shortest path from entry to exit as a string of `N`, `E`, `S`, `W`.
- `maze.shortest_path()` returns the set of `(x, y)` cells on that path.

## Team and project management

### Roles

- **riccastr:** the maze generation in `mazegen/maze.py`, the config parser and the main program in `a_maze_ing.py`, the output file, the Makefile and the package.
- **mpinto-d:** the `Cell` class in `mazegen/cell.py`, the menu in `ops.py` and testing.

### Planning

We planned to first get the generator and the output file working, then the terminal display and the menu, and to finish with the norm and the package.

How it went: we started strong meeting at one of our places and working and were motivated followed by a brief period of procrastination and being busy with other projects but we got there eventually!

### What worked well and what could be improved

What worked well:

- The error handling: every wrong config value gives a clear message instead of a crash.
- The seed: the same seed always gives the same maze.
- The Pac-Man mode ends up with no dead ends.

What could be improved:

- We should have run flake8 and mypy from the start instead of fixing everything at the end.

### Tools

- Git and GitHub
- Python virtual environments (`venv`)
- `flake8` and `mypy` for the norm, `build` for the package, `make`
- Claude, an AI assistant (see below)

## Resources

- [Maze generation algorithm](https://en.wikipedia.org/wiki/Maze_generation_algorithm), Wikipedia
- [Maze Generation: Recursive Backtracking](https://weblog.jamisbuck.org/2010/12/27/maze-generation-recursive-backtracking), Jamis Buck
- [Think Labyrinth: Maze Algorithms](https://www.astrolog.org/labyrnth/algrithm.htm), Walter D. Pullen (perfect and braid mazes)
- [PEP 257, Docstring Conventions](https://peps.python.org/pep-0257/)

### How we used AI

We used Claude (an AI assistant made by Anthropic) for these tasks:

- Reviewing the project against the subject.
- Answering questions and teaching concepts
- A first draft of this README, which we then edited.
