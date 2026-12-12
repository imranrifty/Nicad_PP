# NiCad++: An Incremental Clone Detector for Evolving Software Systems

Imran Rahman Ifty · Khulna University

Incremental clone detection over the revision history of a software system, built on
[NiCad 6.2](https://www.txl.ca/txl-nicaddownload.html).

NiCad processes every revision from scratch: it extracts and normalizes every code fragment of the
snapshot, then compares every fragment with every other one. Over a few hundred revisions almost all
of that work is repeated — consecutive revisions of a real repository differ in a handful of files.

NiCad++ runs the same detection incrementally:

- only **added and modified** files are extracted and normalized; the blocks of unchanged files are
  carried over from the previous revision (no TXL run),
- only the **new blocks** are compared — with the previous blocks and with each other; clone pairs
  between two unchanged blocks are taken from the previous revision,
- clone **class ids stay stable** across revisions, so classes can be followed over the history.

The result of a revision is the clone-pair and clone-class file NiCad would have written for that
revision. `nicadpp-compare` and `MODE=verify` check this revision by revision against a full NiCad
run.

## Requirements

| | |
|---|---|
| NiCad 6.2 | this repository; build it with `make` |
| [FreeTXL](https://www.txl.ca/) 10.8+ | NiCad's parsers |
| gcc | NiCad's tools and `clonepairs_rev.c` |
| Python 3.6+ | revision download, block bookkeeping, class tracking |
| git | revision snapshots |
| Cygwin | on Windows — NiCad does not run under native Windows. Linux and macOS work too |

Languages: C, C#, Java, Python, PHP, Ruby, Rust, Swift, and the others NiCad supports.

## Install

In a Cygwin terminal, in this folder:

```bash
make                # NiCad's TXL parsers and C tools
./install_nicadpp   # NiCad++: compiles the comparison engines, checks the dependencies
```

Run everything from this folder, with relative paths (`./scripts/…`, `systems/…`).
Step by step, including the Cygwin packages: [GUIDE.md](GUIDE.md).

If `make` stops with `tpc: No such file or directory`, run `./install_nicadpp` and then `make`
again: git does not keep file dates, so NiCad's generated C looks older than the Turing+ sources
it was generated from, and `install_nicadpp` corrects that.

`install_nicadpp` also installs into an existing NiCad installation elsewhere — including NiCad 7,
where it adds the NiCad 6 script names it uses.

## Usage

```bash
# 1. revisions 1..200 of a repository -> systems/laravel_framework/r1 … r200 + commits.xml
./scripts/git_downloader https://github.com/laravel/framework.git laravel_framework 1 200

# 2. clone detection over those revisions, Type-3 (70% similarity)
./scripts/nicadpp functions php systems/laravel_framework type3-2 1 200
```

`nicadpp granularity language systems/<name> config first last` — granularity `functions` or
`blocks`, config a file in `config/` (`type1`, `type2`, `type3-2`, …), one config per run.
A stopped run continues where it left off.

Results land in `systems/laravel_framework/nicadpp_type3-2/`:

| File | Content |
|---|---|
| `r<N>_functions.xml`, `r<N>_functions-blind.xml` | potential clones (as NiCad writes them) |
| `r<N>_functions-blind-clones/…-clones-0.30.xml` | clone pairs of the revision |
| `…-clones-0.30-classes.xml` | clone classes, ids kept across revisions |
| `…-clones-0.30-classes-changes.csv` | per class: unchanged / grown / shrunk / merged / split / new / removed |
| `nicadpp_functions_type3-2.csv` | per revision: changed files, blocks, pairs (+/−), classes, comparisons, times |

For snapshots that are already on disk without a change set (`systems/<name>/r1`, `r2`, `r3`, …),
`./scripts/get-change.sh systems/<name> <language>` writes one into every revision folder.
After `git_downloader` it is not needed.

## Measuring against NiCad

```bash
./scripts/nicadpp-compare functions php systems/laravel_framework type3-2 1 200
```

Runs three setups on the same revisions — full NiCad, incremental extraction with full detection,
and fully incremental — and writes a table of their times per phase, the number of comparisons, and
whether the clone pairs and classes of setups 2 and 3 equal those of setup 1
(`systems/<name>/nicad_3setups_functions_type3-2.md`).

## Documentation

[GUIDE.md](GUIDE.md) — install, every command, the options, the output files, troubleshooting.

NiCad's own documentation is in [00-README-NiCad6.txt](00-README-NiCad6.txt) and
[config/00-README.txt](config/00-README.txt).

## What NiCad++ adds

Everything else in this repository is NiCad 6.2, unchanged.

| Path | |
|---|---|
| `scripts/nicadpp` | the incremental pipeline |
| `scripts/nicadpp.py` | block bookkeeping, pair carry-over, class-id tracking, verification |
| `scripts/nicadpp-compare` | the three-setup benchmark |
| `scripts/git_downloader`, `git_downloader.py` | git repository → revision snapshots + `commits.xml` |
| `scripts/get-change.sh`, `get-change.ps1`, `get-change.bat` | change set per revision, written into the snapshots |
| `scripts/compare_blocks.py` | checks that the setups extracted the same blocks |
| `scripts/FindClonePairs2` | `FindClonePairs` for `clonepairs2.x` |
| `tools/clonepairs_rev.c` | incremental clone-pair detection (default engine) |
| `tools/clonepairs2.c`, `clonepairs2.diff` | NiCad's `clonepairs.c` made incremental, and the diff |
| `install_nicadpp` | builds the above, or installs it into another NiCad installation |

## Acknowledgments

I would like to express my sincere gratitude to my supervisors, **Dr. Manishankar Mondal** and
**Dr. Chanchal K. Roy**, for their invaluable guidance, insightful feedback, and continuous support
throughout the development of NiCad++. Their expertise and contributions to the field of software
clone detection have been a great source of inspiration for this work. I am deeply grateful for
their encouragement and mentorship, which have contributed significantly to the development and
refinement of this framework.

## License and attribution

NiCad++ is developed on top of the original NiCad clone detector by Cordy and Roy [1]. It extends
NiCad 6.2 with incremental extraction and clone-pair comparison for evolving software systems.

NiCad is Copyright 2011–2020 J.R. Cordy and C.K. Roy, Queen's University, and is included here
under [its own license](LICENSE.txt). Published work that uses NiCad++ must acknowledge NiCad, as
NiCad's license requires. See [NOTICE.md](NOTICE.md) for what each license covers and for what has
been added.

[1] J.R. Cordy and C.K. Roy, "The NiCad Clone Detector," in *Proc. IEEE 19th International
Conference on Program Comprehension (ICPC)*, 2011, pp. 219–220,
doi: [10.1109/ICPC.2011.26](https://doi.org/10.1109/ICPC.2011.26).
