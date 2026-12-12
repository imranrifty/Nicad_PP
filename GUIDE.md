# NiCad++ — Installation and Usage

Imran Rahman Ifty · Khulna University

**Cygwin is required.** NiCad does not run under native Windows, and NiCad++ is run from a Cygwin
terminal. Everything below is done there.

1. [Install](#1-install)
2. [Get revisions](#2-get-revisions)
3. [Revisions you already have](#3-revisions-you-already-have)
4. [Run](#4-run)
5. [Output](#5-output)
6. [The three setups](#6-the-three-setups)
7. [Options](#7-options)
8. [Troubleshooting](#8-troubleshooting)

## 1. Install

Install [Cygwin](https://www.cygwin.com/) and select these packages in its setup:

```
gcc-core    make    python3    git
```

Then install [FreeTXL](https://www.txl.ca/) 10.8 or later, which NiCad's parsers need.
Open a Cygwin terminal, go to the NiCad++ folder, and check what is there:

```bash
cd /cygdrive/c/path/to/Nicad++
gcc --version
make --version
python3 --version
txl -V
```

Build everything:

```bash
./install_nicadpp
```

It compiles whatever is not compiled yet — NiCad's C tools and its TXL parsers, with NiCad's own
`tools/Makefile` and `txl/Makefile`, and then NiCad++'s two comparison engines — makes the scripts
executable, removes Windows line endings and checks the dependencies. The TXL parsers take a few
minutes the first time; after that the command is quick, and running it again builds nothing.
Ready to go.

`make` builds NiCad on its own, the way NiCad documents it; run `./install_nicadpp` afterwards.
`NO_BUILD=1 ./install_nicadpp` installs NiCad++ without building NiCad.

Always run from this folder with relative paths (`./scripts/…`, `systems/…`), which also keeps a
path with a space in it working.

## 2. Get revisions

```bash
./scripts/git_downloader https://github.com/laravel/framework.git laravel_framework 1 200
```

→ `systems/laravel_framework/r1 … r200` and `systems/laravel_framework/commits.xml`.
The change sets come with it; nothing else to do.

Revision 1 is the oldest commit of the first-parent history of the default branch. Each `r<N>/` is
an exact copy of the source files of that commit. Snapshots from an earlier run are reused, as is
the git clone in `systems/.repos/`.

```bash
./scripts/git_downloader https://github.com/laravel/framework.git laravel_framework --info
```

shows how many revisions the repository has and which language was detected. Check it first: a
repository's first revisions are sometimes empty — JHotDraw's revision 1 is an empty CVS import, so
its window starts at r2:

```bash
./scripts/git_downloader https://github.com/wumpz/jhotdraw.git --info
./scripts/git_downloader https://github.com/wumpz/jhotdraw.git jhotdraw 2 200 --lang java
```

A local clone path works in place of a URL.

| Option | |
|---|---|
| `--lang php` | NiCad language (default: detected): java, c, cs, py, php, rb, swift, rust |
| `--ext .php` | explicit extensions, overrides `--lang` |
| `--ref BRANCH` | another branch, tag or commit |
| `--history all` | all commits instead of the first-parent history |
| `--clone PATH` | use this existing clone |
| `--update` | fetch new commits into the clone first |
| `--force` | rewrite all snapshots |
| `--workers N` | parallel snapshot writers |

## 3. Revisions you already have

For snapshots that are already on disk without a change set —
`systems/somerepo/r1`, `r2`, `r3`, … — write one:

```bash
./scripts/get-change.sh systems/somerepo java
./scripts/get-change.sh systems/somerepo java 1 200     # or a range
```

→ a `changes` file in every revision folder, listing the files that differ from the previous
revision, which NiCad++ reads as its change set:

```
D "src/Support/Gone.java"
A "src/Support/New.java"
M "src/Support/Str.java"
```

The revisions must be consecutive — `r<N>` is compared with `r<N-1>`. The first revision of the
range lists every file as added, which is harmless: NiCad++ runs the first revision as a baseline
anyway. The language is NiCad's (`java`, `c`, `cs`, `py`, `php`, `rb`, `rs`, `swift`, …) or a bare
extension.

## 4. Run

```bash
./scripts/nicadpp functions java systems/somerepo type3 1 200
```

`granularity language systems/<name> config first last`

| Argument | |
|---|---|
| granularity | `functions` or `blocks` |
| language | NiCad language name |
| systems/\<name\> | the folder with `r<N>/` |
| config | a file in `config/` without `.cfg`: `type1`, `type2`, `type3`, `type3-2`, … |
| first, last | revision numbers |

One config per run. A stopped run continues where it left off — finished revisions are skipped. A
revision that fails is left out and the next one is run as a baseline; running the same command
again retries the ones left out.

Only the added and modified files of a revision are extracted and normalized; the blocks of
unchanged files are carried over from the previous revision. Only the new blocks are compared, with
the previous blocks and with each other; clone pairs between two unchanged blocks are taken from
the previous revision. Clone class ids stay the same across revisions.

## 5. Output

`systems/somerepo/nicadpp_type3/`

| File | |
|---|---|
| `r<N>_functions.xml`, `r<N>_functions-blind.xml` | potential clones, as NiCad writes them |
| `r<N>_functions-blind-clones/…-clones-0.30.xml` | clone pairs of the revision |
| `…-clones-0.30-classes.xml` | clone classes, ids kept across revisions |
| `…-clones-0.30-classes-changes.csv` | per class: unchanged / grown / shrunk / merged / split / new / removed |
| `nicadpp_functions_type3.csv` | per revision: changed files, blocks, pairs (+/−), classes, comparisons, times |
| `nicadpp_functions_type3.log` | the full log, every step of every revision |

NiCad writes one result set per clone type:

| Clone type | Folder | File |
|---|---|---|
| Type-1 (exact) | `r<N>_functions-clones/` | `…-clones-0.00.xml` |
| Type-2 (renamed) | `r<N>_functions-blind-clones/` | `…-blind-clones-0.00.xml` |
| Type-3 (near-miss, UPI 0.30 = ≥ 70 % similar) | `r<N>_functions-clones/` | `…-clones-0.30.xml` |

## 6. The three setups

```bash
./scripts/nicadpp-compare functions java systems/somerepo type3 1 200
```

Runs all three on the same revisions and writes the comparison table
`systems/somerepo/nicad_3setups_functions_type3.md`: the time of each phase per revision, the
number of comparisons, and whether the clone pairs and classes of IB and II equal those of B.

| Setup | | Results in |
|---|---|---|
| **B** | full extraction + full detection (NiCad) | `nicadfull_type3/` |
| **IB** | incremental extraction + full detection | `nicadext_type3/` |
| **II** | incremental extraction + incremental detection | `nicadpp2_type3/` |

One at a time, in this order:

```bash
./scripts/nicadpp-compare functions java systems/somerepo type3 1 200 b
./scripts/nicadpp-compare functions java systems/somerepo type3 1 200 ib
./scripts/nicadpp-compare functions java systems/somerepo type3 1 200 ii
```

A setup that is already done is not run again, so the last command prints the table for all three.
`b` takes a thread count — `… 1 200 8 b` runs 8 revisions of the baseline at the same time, each
still timed on its own. A stopped run is continued by the same command: every finished revision
keeps its own times.

Check that the three extracted the same blocks:

```bash
python scripts/compare_blocks.py systems/somerepo 1 200 --config type3
```

## 7. Options

Set as environment variables, e.g.
`STEPS=1 ./scripts/nicadpp functions java systems/somerepo type3 1 200`.

| Variable | |
|---|---|
| `ENGINE=rev` (default) | compare with `tools/clonepairs_rev.x` |
| `ENGINE=clonepairs2` | compare with `tools/clonepairs2.x` (NiCad's `clonepairs.c` made incremental); output in `nicadpp2_<config>/` |
| `CHANGES=auto` (default) | change set from the `changes` file of the revision, else the content hashes of the two snapshots, else `commits.xml`. `CHANGES=hash` ignores the `changes` files, `CHANGES=file` uses only them. The log line `change set from …` says which was used |
| `FULL_PCT=80` (default) | run a revision as a baseline when at least 80 % of the source files (and more than 20) were added or modified — extracting almost everything incrementally is slower than extracting it directly. `FULL_PCT=off` to switch the rule off |
| `ONFAIL=skip` (default) | a revision that fails is left out and the run goes on with the next one, which is run as a baseline. The ones left out are listed at the end and in `nicadpp_<gran>_<config>_skipped.txt`; the same command run again retries only them |
| `ONFAIL=stop` | end the run at the first revision that fails |
| `SKIP_MAX=5` (default) | end the run after this many failures in a row — the cause is then the installation or the configuration, not the revisions |
| `STEPS=1` | print every step of every revision |
| `MODE=full` | standard NiCad on every revision, into `nicadfull_<config>/` |
| `MODE=incext` | incremental extraction, full detection, into `nicadext_<config>/` |
| `MODE=verify` | compare the incremental results with the full ones, revision by revision (EQUAL / DIFF) |
| `OUT_NAME=folder` | another output folder name |

`MODE=full` takes a thread count as a seventh argument: `./scripts/nicadpp … 1 200 8`.

The header comments of `scripts/nicadpp`, `scripts/nicadpp-compare` and `tools/clonepairs_rev.c`
document the rest: the incremental bookkeeping step by step, how a stopped run is resumed, and how
to call the comparison engines by hand.

## 8. Troubleshooting

| | |
|---|---|
| `$'\r': command not found`, `unexpected end of file` | Windows line endings — run `./install_nicadpp` again |
| `Permission denied` | `./install_nicadpp` makes the scripts executable; otherwise run them as `bash scripts/nicadpp …` |
| `tpc: No such file or directory` from `make` | NiCad's `tools/*.c` is generated from its Turing+ sources and ships ready to compile, but git does not keep file dates, so after a clone it looks older than those sources and `make` tries to regenerate it. Run `./install_nicadpp`: it corrects the dates, and if `make` still refuses it compiles the eight C tools itself. `tpc` is not needed |
| `NiCad is not built: tools/…` , `./tools/streamprocess.x: No such file or directory` | `./install_nicadpp` — it builds NiCad's tools. If it reports `make failed in tools/`, read the compiler output it prints |
| `tools/clonepairs.x not found` | build NiCad first: `make` |
| One revision fails | it is left out and the next one is run as a baseline, so the rest of the range is still complete. Run the same command again to retry it; `ONFAIL=stop` to end the run instead |
| `tools/clonepairs2.x not built` | only needed for `ENGINE=clonepairs2`; NiCad's C runtime (`main.c`, `TLI.c`, `TLS.c`, `UNIX64/`) must be in `tools/` |
| `txl not found in PATH` | install FreeTXL 10.8 or later |
| `is in use by another run` | two runs on the same system; wait, or delete `systems/<name>/.nicad_lock` if none is active |
| Cygwin cannot make the scripts executable | add `none /cygdrive cygdrive binary,noacl,posix=0,user 0 0` to `/etc/fstab` and open a new terminal |
| A path with a space fails | use relative paths: `./scripts/…`, `systems/…` |
| Speedup below 1 on a tiny test | the fixed cost per revision dominates; measure on a real system |

After updating NiCad++, run `./install_nicadpp` again. Revisions computed by an older version are
recomputed once.
