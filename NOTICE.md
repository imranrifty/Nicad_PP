# Notice

NiCad++ is a fork of the **NiCad clone detection system, version 6.2** (13 November 2020),
Copyright 2011–2020 James R. Cordy and Chanchal K. Roy, Software Technology Laboratory,
Queen's University. NiCad is included here in full and is covered by its own license,
[LICENSE.txt](LICENSE.txt).

**No file of the NiCad distribution has been modified.** NiCad++ consists of files added next to
it:

- `scripts/nicadpp`, `scripts/nicadpp.py` — incremental clone detection over revisions
- `scripts/nicadpp-compare` — the three-setup benchmark
- `scripts/git_downloader`, `scripts/git_downloader.py` — revision snapshots from a git repository
- `scripts/get-change.sh`, `scripts/get-change.ps1`, `scripts/get-change.bat` — change set per
  revision
- `scripts/compare_blocks.py` — block comparison between the setups
- `scripts/FindClonePairs2` — NiCad's `FindClonePairs` for `clonepairs2.x`
- `tools/clonepairs_rev.c` — incremental clone-pair detection
- `tools/clonepairs2.c`, `tools/clonepairs2.diff` — see below
- `install_nicadpp`, `README.md`, `GUIDE.md`, `NOTICE.md`, `CHANGELOG.md`

`tools/clonepairs2.c` is a **derived copy** of NiCad's `tools/clonepairs.c` (itself C generated from
NiCad's Turing+ source), changed so that only new blocks are compared. NiCad's original file is
unchanged and still in place. Every change is marked `NICAD-INC` in the source and listed in
`tools/clonepairs2.diff`.

`examples/JHotDraw` and `examples/monit` are third-party sample systems that ship with NiCad, each
under its own license (see the license files in those folders).

## Using NiCad++ in published work

NiCad's license requires that **proper acknowledgement of the use of NiCad** is made in all
published work that derives from or depends on it. Work using NiCad++ must cite NiCad:

> J.R. Cordy and C.K. Roy. *The NiCad Clone Detector.* In Proceedings of the 19th IEEE
> International Conference on Program Comprehension (ICPC 2011), Tool Demo Track, Kingston,
> Canada, June 2011, pp. 219–220. doi:10.1109/ICPC.2011.26

NiCad's license also permits redistribution only free of charge and with the NiCad distribution
retained in its entirety, which this repository does.

## Which license covers what

| | |
|---|---|
| [`LICENSE.txt`](LICENSE.txt) | NiCad 6.2: `txl/`, `tools/` and `scripts/` apart from the files listed above, `config/`, `examples/`, and NiCad's own `*.txt` documentation. Copyright 2011–2020 J.R. Cordy and C.K. Roy. |
| [`LICENSE`](LICENSE) (Apache 2.0) | the NiCad++ files listed above. Copyright 2026 Imran Rahman Ifty, Khulna University. |

Apache 2.0 is not, and cannot be, granted over NiCad. The repository **as a whole** may therefore be
redistributed only on NiCad's terms: entire, free of charge, and with acknowledgement of use in
published work.
