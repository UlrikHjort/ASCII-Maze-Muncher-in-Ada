# ASCII Maze Muncher in Ada

<p align="center">
  <img src="https://img.shields.io/badge/Ada-2012-blue.svg" alt="Ada 2012">
  <img src="https://img.shields.io/badge/license-MIT-green.svg" alt="MIT License">
</p>

![ASCII MAze Muncher](muncher.gif)

A classic maze chase game written in Ada with ASCII graphics.

## Features

- Classic maze gameplay with chase mechanics
- ASCII art graphics with ANSI colors
- 4 ghosts
- Power pellets to turn ghosts vulnerable
- Score tracking and lives system


## Requirements

- GNAT Ada compiler (gnatmake)
- Terminal with ANSI color support
- Linux/Unix environment (uses stty for terminal control)
- Make (optional, for building with Makefile)


## Building


```bash
make              # Build the game
make run          # Build and run
```


## Running

```bash
./bin/maze_muncher
# or after installing
maze_muncher
# or with make
make run
```

## Controls

- **Arrow Keys** or **WASD** - Move the Muncher
- **Q** - Quit the game
- **Space** - Start game / Play again

## How to Play

- Eat all the dots (·) to win!
- Avoid the ghosts (M) - they will make you lose a life
- Eat power pellets (●) to turn ghosts blue and vulnerable
- When ghosts are blue (ω), you can eat them for points!
- You have 3 lives - don't let the ghosts catch you!

## Scoring

- Dot: 10 points
- Power Pellet: 50 points
- Eating a frightened ghost: bonus points

