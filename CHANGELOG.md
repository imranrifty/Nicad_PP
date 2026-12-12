# Changelog

## 1.0.4 — 12 December 2026

- `make` could still stop with `tpc: No such file or directory` after 1.0.2 set the dates of
  NiCad's generated C: whether make reads a file date the way the shell does depends on the file
  system, so deciding which files look older than their sources was the wrong thing to decide.
  All of them are set now, unconditionally.
- And if `make` refuses anyway, `install_nicadpp` compiles NiCad's eight C tools itself, with the
  same `gcc` command `tools/Makefile` uses, so no file date is consulted at all. Verified by
  running a detection with the tools built that way: same clone pairs and classes.

## 1.0.3 — 12 December 2026

- `install_nicadpp` builds NiCad itself when it is not built: NiCad's C tools with its
  `tools/Makefile` and its TXL parsers with its `txl/Makefile`, only what is missing, and never
  through NiCad's top-level `Makefile` — that one runs `make clean` in both first and would throw
  away the 115 compiled parsers. `./install_nicadpp` on its own is now the whole installation;
  `make` still works as NiCad documents it. `NO_BUILD=1` installs NiCad++ without building NiCad.
- A missing compiler or a failed build is reported with the compiler's own output, and
  uncompiled TXL parsers are counted and named.

## 1.0.2 — 12 December 2026

- A fresh clone could not be built: NiCad's `tools/Makefile` regenerates `tools/*.c` from its
  Turing+ sources with `tpc` when a `.t` or `.i` file is newer, and git does not keep file dates,
  so `tools/linetable.i` and `tools/nicadsize.i` are written a few milliseconds after the `.c`
  files they are compared with. `make` then stopped with `tpc: No such file or directory`.
  `install_nicadpp` now sets the dates of NiCad's generated C — only the files `tpc` generates,
  and only when `tpc` is really not installed — so `make` compiles them. No NiCad file is changed.
- `scripts/nicadpp` names this case in its "NiCad is not built" message.

## 1.0.1 — 12 December 2026

- A revision that fails no longer ends the run: it is left out and the next revision is run as a
  baseline, so the revisions before and after it are complete. The ones left out are listed at the
  end of the run and in `nicadpp_<gran>_<config>_skipped.txt`, and the same command run again
  retries only them. `ONFAIL=stop` keeps the old behaviour; `SKIP_MAX` (default 5) ends the run
  after that many failures in a row.
- `scripts/nicadpp` checks that the NiCad programs it runs are built (`clonepairs.x`,
  `cloneclasses.x`, and `streamprocess.x` when the configuration normalizes) and says to run
  `make`, instead of failing on every revision inside `scripts/Rename`. `install_nicadpp` checks
  `streamprocess.x` too.

## 1.0.0 — 12 December 2026

First release. NiCad 6.2 with incremental clone detection over revision histories.

- `scripts/nicadpp` — incremental detection: only added and modified files are extracted and
  normalized, only new blocks are compared, clone pairs between unchanged blocks are carried over
  from the previous revision, and clone class ids stay the same across revisions. The result of a
  revision is the clone-pair and clone-class file NiCad would have written for it.
- Two comparison engines: `tools/clonepairs_rev.x` (default) and `tools/clonepairs2.x`
  (NiCad's `clonepairs.c` made incremental, `ENGINE=clonepairs2`).
- The change set of a revision is read from the snapshots — a `changes` file written by
  `scripts/get-change.sh` (`get-change.ps1` on Windows), or content hashes — instead of the git
  history, so the incremental extraction sees exactly the files a full extraction sees.
- `scripts/git_downloader` — revision snapshots and change sets from a git repository.
- `scripts/nicadpp-compare` — runs the three setups (B, IB, II) on the same revisions, times each
  phase, counts the comparisons, and checks the clone pairs and classes of IB and II against B.
  Also `MODE=verify` and `scripts/compare_blocks.py`.
- Runs resume after being stopped; finished revisions are not computed again.

### Renamed from the pre-release version

| Before | Now |
|---|---|
| `scripts/NiCadInc` | `scripts/nicadpp` |
| `scripts/nicadinc.py` | `scripts/nicadpp.py` |
| `scripts/NiCadCompare` | `scripts/nicadpp-compare` |
| `install_nicadinc` | `install_nicadpp` |
| `nicadinc_<config>/` | `nicadpp_<config>/` |
| `nicadinc2_<config>/` | `nicadpp2_<config>/` |
| `nicadincext_<config>/` | `nicadext_<config>/` |
| `nicadinc_<gran>_<config>.csv` | `nicadpp_<gran>_<config>.csv` |

Results of an earlier run are picked up again after renaming their folders and CSVs accordingly;
otherwise the revisions are computed again.
