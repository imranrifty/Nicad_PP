# systems/

The systems under analysis. One folder per system, each holding its revision snapshots.

Nothing in here is part of NiCad++, so nothing in here is in the repository — only this file.

```
systems/
  .repos/                 git clones git_downloader made (reused between runs)
  laravel_framework/
    r1/ r2/ … r200/       one exact snapshot of the source files per revision
    r<N>/changes          the files that differ from r<N-1>  (A / M / D)
    commits.xml           per-revision change sets
    manifests/r<N>.tsv    blob id <TAB> path of every source file
    changes.csv           per revision: files, lines, changes, churn
    nicadpp_type3-2/      results of a run
```

## Filling it

From a git repository — snapshots and change sets in one step:

```bash
./scripts/git_downloader https://github.com/laravel/framework.git laravel_framework 1 200
```

From snapshots you already have, as `systems/<name>/r1`, `r2`, `r3`, … — this writes the missing
`changes` file into each one:

```bash
./scripts/get-change.sh systems/<name> <language>
```

The revisions must be consecutive and numbered from `r1` upwards: `r<N>` is compared with `r<N-1>`.

Then run the detection on them:

```bash
./scripts/nicadpp functions php systems/laravel_framework type3-2 1 200
```

See [../GUIDE.md](../GUIDE.md) §2 and §3.
