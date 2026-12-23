# claude-config

Shared Claude Code setup: NetCourier skills, subagents, global CLAUDE.md and settings. This repo is the single source: each Claude profile links to these files, so an edit here applies everywhere.

## Skills

| Skill | Use it for |
|---|---|
| `nc-coding-standard` | New-stack code: package layout, naming, controllers, DTO records, MapStruct mappers, netcourier-ng services, validators, `ApiResponse` |
| `nc-ui-screen` | Back office v2 and client portal screens with the metafour-ui-v2 theme |
| `nc-feature-design` | A short design from a ticket or spec before coding: scope, repos, API/DDL changes, release order, risks |
| `nc-report-field` | Adding a column or filter to the Custom Job Report across all repos |
| `nc-release-sync` | Syncing a release branch (`nc-release-NN`) with its base, or porting a ticket to it |
| `nc-browser-test` | Manual testing on ncdev1 in Claude Desktop's built-in browser |
| `ncdev1-cypress` | Running or writing Cypress tests (netcourier-ui-tests) against ncdev1 |
| `nc-ticket-comment` | Jira or Bugzilla comments and replies: fixed, not a bug, needs info, analysis |

Each folder holds one `SKILL.md`. Its `description` tells Claude when to use the skill.

`CLAUDE.global.md` is the global instructions file, linked as `~/.claude/CLAUDE.md` in each profile. It is not named `CLAUDE.md` so Claude doesn't also load it as project instructions when you work in this repo.

`settings.global.json` is the shared user settings (plugins, deny rules, auto mode), linked as `settings.json` in each profile. Changes made from Claude (`/config`, enabling a plugin) land here, so review `git diff` before committing. Never put tokens or other secrets in it.

`agents/` holds custom subagents (`<name>.md`), linked as `agents/` in each profile. Agents made with `/agents` at user level are saved here.

## Install

Link every skill into each Claude profile you use. `~/.claude` is the default profile (also used by Claude Desktop). Add other profiles, such as `~/.claude-office`, to the loop.

```bash
REPO=~/workspace21/claude-config
for profile in ~/.claude ~/.claude-office; do
  mkdir -p "$profile/skills"
  ln -sfn "$REPO/CLAUDE.global.md" "$profile/CLAUDE.md"
  ln -sfn "$REPO/settings.global.json" "$profile/settings.json"
  ln -sfn "$REPO/agents" "$profile/agents"
  for skill in "$REPO"/*/; do
    [ -f "$skill/SKILL.md" ] || continue
    ln -sfn "${skill%/}" "$profile/skills/$(basename "$skill")"
  done
done
```

Run it again after adding a skill. The links break if the repo moves, so keep it at the same path or rerun the loop.

Check with `ls -l ~/.claude/skills`. A new Claude session lists the skills.

## Edit a skill

1. Edit `<skill>/SKILL.md` here. Changes apply to new sessions in every linked profile.
2. Keep the frontmatter: `name` must match the folder name. `description` says when to use the skill and when not.
3. Commit and push. On other machines, `git pull` is enough.

## Upload to claude.ai

claude.ai takes a zip per skill. Zips are not in git (`.gitignore`). Rebuild them before uploading:

```bash
./build-zips.sh
```

This writes `<skill>.zip` for every folder with a `SKILL.md`.
