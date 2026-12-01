# ui-change-pipeline

The order of steps for any UI change, from planning the user's questions to the owner's sign-off. Includes a Claude Code hook and a git pre-commit gate that enforce it.

A Claude Code skill. It is part of [cosmisk-skills](https://github.com/vishant-art/cosmisk-skills), a set of skills for running Meta ads for D2C brands. The lessons come from Smashed, our performance marketing agency. Published by [Cosmisk](https://cosmisk.com).

## Install

```bash
git clone https://github.com/vishant-art/ui-change-pipeline ~/.claude/skills/ui-change-pipeline
```

Start a new Claude Code session and the skill loads. To use it in one project only, clone it into that project's `.claude/skills/` folder.

## Inside

- `SKILL.md`: the method and the rules, with the reason for each.
- `scripts/`: helper scripts. Run any of them with `--help` first.
- `references/`: longer reference material the skill reads when needed.

## Use with care

Read the rules in SKILL.md before letting Claude apply anything to a live account, start with dry runs, and check every change it reports. Example numbers are labelled as examples. Nothing here promises a result.

## Licence

MIT. See [LICENSE](LICENSE).
