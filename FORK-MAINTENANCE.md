# Fork maintenance notes (jxmx/xlxd)

How this fork tracks LX3JL/xlxd while carrying local changes and
cherry-picked upstream PRs.

## Layout

| Ref             | What it is                                              |
|-----------------|---------------------------------------------------------|
| `upstream`      | Remote: https://github.com/LX3JL/xlxd.git (read-only)   |
| `origin`        | Remote: git@github.com:jxmx/xlxd.git (this fork)        |
| `master`        | Pure mirror of `upstream/master`. Never commit here.    |
| `jxmx`          | `master` + local changes + cherry-picked PRs. Deploy this. |
| `pr-NNN`        | Local snapshot of upstream PR #NNN (throwaway)          |

The dashboard lives in a separate repo and is not maintained here.

## Carried changes on `jxmx`

Keep this list current. Remove entries once upstream merges them.

| Upstream PR | Upstream SHA | Description                                   | Status |
|-------------|--------------|-----------------------------------------------|--------|
| [#279](https://github.com/LX3JL/xlxd/pull/279) | caf910d | XLXd 2.7.0: config file, audio tuning guide (MW0MWZ) | open upstream |

To see what `jxmx` carries on top of upstream at any time:

    git log --oneline master..jxmx

## One-time setup (new clone)

    git clone git@github.com:jxmx/xlxd.git && cd xlxd
    git remote add upstream https://github.com/LX3JL/xlxd.git
    git fetch upstream
    git checkout jxmx
    git config rerere.enabled true    # remember conflict resolutions

## Routine: sync with upstream

    git fetch upstream
    git checkout master
    git merge --ff-only upstream/master
    git push origin master

    git checkout jxmx
    git rebase master
    git range-diff ORIG_HEAD...HEAD          # review what changed (optional)
    git push --force-with-lease origin jxmx

If `merge --ff-only` fails, someone committed to `master` by mistake.
Move those commits to `jxmx` and reset `master` to `upstream/master`.

When upstream has merged a PR we cherry-picked, `git rebase` sees the
patch is already there and drops our copy. If upstream changed the PR
before merging it, you get a conflict instead. Resolve it by taking
upstream's version (`git rebase --skip` for that commit is usually right).
Then update the table above.

## Routine: cherry-pick an upstream PR

    git fetch upstream pull/NNN/head:pr-NNN
    git log --oneline master..pr-NNN         # check exactly what's included
    git checkout jxmx
    git cherry-pick -x master..pr-NNN        # -x records the source SHA
    git branch -D pr-NNN                     # optional cleanup

Fetch `pull/NNN/head` rather than the contributor's branch. Many PRs
come from the contributor's own `master` (e.g. #279), which keeps moving.
The PR ref plus `-x` pins exactly what was reviewed.

If the PR is updated later and you want the new version: revert or drop
the old commits (`git rebase -i master` on a workstation), then
cherry-pick the new range.

Add a row to the "Carried changes" table.

## Routine: local changes (Debian paths etc.)

- Commit them on `jxmx` as small, single-purpose commits. That keeps
  rebases easy and makes each change easy to drop.
- Anything that would be useful upstream: branch off `master`, make the
  change, push to `origin`, open a PR against LX3JL/xlxd. Once it's merged,
  the next rebase drops our copy.
- Consider a `debian/` packaging dir with quilt patches for path changes.
  It leaves the source tree untouched and minimizes rebase conflicts.

## Releases / deploys

Tag what you deploy so you can return to a known-good build after a
rebase rewrites `jxmx`:

    git tag -a v2.7.0-jxmx1 -m "Deployed to <host> on <date>"
    git push origin v2.7.0-jxmx1

## GitHub settings

- Default branch of jxmx/xlxd: `jxmx` (Settings -> Branches).
- `jxmx` is rebased and force-pushed. Don't base other work on it
  without expecting history rewrites.
- jxmx/xlxd-evo: archive it once everything useful is on `jxmx` here.
