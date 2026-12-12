# Changelog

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
