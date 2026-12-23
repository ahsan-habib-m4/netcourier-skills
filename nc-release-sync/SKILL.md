---
name: nc-release-sync
description: Sync a NetCourier release branch (nc-release-NN) with its base branch (e.g. eu27) across the NetCourier/Metafour repos, or port a ticket to a release branch, with conflict rules and checks. Use when asked to sync, rebase or update nc-release-*, or cherry-pick an NC-#### ticket to a release.
---

# NetCourier release sync

Remotes: `origin` is the user's fork, `upstream` is Metafour-Int. Confirm the release branch and base branch if they are not stated.

## Hard rules
- Never push. The user pushes.
- Rebase and merge commits are allowed only as part of a sync the user asked for. For ports, use `cherry-pick -n` and leave the changes uncommitted.
- Do not run a Maven build unless asked. State that it was not compiled.
- Stop if a repo has uncommitted changes. Never stash or discard them.
- One repo at a time, in dependency order. Report the checks and stop before the next repo.

## Repo order
netcourier-parent, metafour-cloud, metafour-auth, netcourier-models, netcourier-ng, netcourier-api, netcourier-jobimport, netcourier-recon, netcourier-integration, netcourier-blend, netcourier-booking, netcourier-cloud, netcourier-online, netcourier-data, netcourier-rs, netcourier-exchange, metafour-ui-v2.

Check that both branches exist on upstream in each repo. Skip and list the ones that lack them.

## Sync one repo
With REL = the release branch and BASE = the base branch:
1. `git status --short`, then `git fetch upstream` and `git fetch origin`.
2. `git switch -c rebase/REL upstream/REL`. If that branch exists, show its state and ask.
3. `git rebase upstream/BASE`
4. `git merge upstream/REL`
5. `git merge origin/REL`
6. `git branch --set-upstream-to=origin/REL`

## Conflicts
- pom versions: keep the release version, never the base SNAPSHOT.
- Keep release-only reverts of base changes. Ask if it is unclear whether a difference is deliberate.
- Message files: re-apply only the keys that belong to the change.
- netcourier-exchange `messages_de.properties` is Latin-1. Keep its encoding (ß is byte 0xDF).
- Some netcourier-models files use CRLF. Check that the diff does not rewrite line endings.

## Port a ticket
1. Find every commit in every repo: `git log upstream/master --no-merges --grep=NC-####`. Include follow-up fixes.
2. Check that each helper, column and label it uses exists on the release branch. Report missing dependencies instead of pulling in other tickets.
3. `git cherry-pick -n <commits>` in order. Drop lines that belong to tickets not in the release.

## Checks per repo
- `git log --oneline HEAD..upstream/BASE`, `HEAD..upstream/REL` and `HEAD..origin/REL` are all empty (sync only).
- `git diff --check` and `git grep -nE '^(<<<<<<<|>>>>>>>)'` find no conflict markers.
- `git diff upstream/BASE --stat` shows only expected release differences. List anything unexpected.

Report per repo: branch, checks, conflicts and how each was resolved, what was not verified.
