# Maximum Clique Detection (MIPS Assembly)

---

## Overview

This project implements a **Maximum Clique Detection algorithm** using **MIPS Assembly language**.

The program reads an **undirected graph** represented as an adjacency matrix from an input file, validates it, and determines the **largest clique** in the graph.

The results are written to an output file, either displaying the maximum clique or indicating that no clique exists.

---

## &#x20;Objectives

- Implement a graph algorithm in low-level MIPS assembly
- Detect the maximum clique using brute-force approach
- Handle file input/output in assembly
- Validate graph correctness

---

## What is a Clique?

A **clique** is a subset of vertices in a graph where **every pair of vertices is connected**.

A **maximum clique** is the largest such subset.

---

## Features

- Reads graph from input file (adjacency matrix)
- Validates input (size, symmetry, diagonal)
- Detects maximum clique (size up to 5)
- Writes results to output file
- Handles errors:
  - Invalid file path
  - Invalid matrix format
  - No clique found

---

## &#x20;Project Structure

```
.
├── main.asm
├── input.txt
├── output.txt
└── README.md
```

---

## How to Run

This program is designed to run using the MARS (MIPS Assembler and Runtime Simulator).

1. Open the program in **MARS simulator**
2. Assemble and run the program
3. Enter the input file path when prompted
4. Check the output in `output.txt`

---

## Input Format

Example adjacency matrix:

```
0 1 1 0
1 0 1 1
1 1 0 1
0 1 1 0
```

- Must be square matrix (2x2 up to 5x5)
- Values must be 0 or 1
- Matrix must be symmetric
- Diagonal must be 0

---

## Output Format

### If clique exists:

```
Maximum clique size: 3
Vertices in maximum clique: 1 2 3
```

### If no clique:

```
no cliques has been detected
```

---

## Algorithm

- Uses **brute-force approach**
- Checks all possible vertex combinations
- Supports clique sizes:
  - 5 → full graph
  - 4 → combinations of 4 vertices
  - 3 → combinations of 3 vertices
  - 2 → edge existence

---

## Constraints

- Maximum graph size: **5 vertices**
- Due to NP-complete complexity of clique problem

---

## Key Concepts Applied

- Graph Theory (Clique Problem)
- MIPS Assembly Programming
- File Handling in Assembly
- Input Validation
- Brute-force Algorithms

---

## Authors

**Anees Hammoudeh**\
**Ahmad Salameh**\
Computer Engineering Students\
Birzeit University

---

## License

This project is for educational purposes. for computer Architecture course with university

---

## Support

If you found this project useful, give it a ⭐ on GitHub!

