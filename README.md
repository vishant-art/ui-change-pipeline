# ui-change-pipeline

The order of steps for any UI change, from planning the user's questions to the owner's sign-off. Includes a Claude Code hook and a git pre-commit gate that enforce it.

A Claude Code skill. It is part of [cosmisk-skills](https://github.com/vishant-art/cosmisk-skills), a set of skills for running Meta ads for D2C brands. The lessons come from Smashed, our performance marketing agency. Published by [Cosmisk](https://cosmisk.com).

## Install

```bash
git clone https://github.com/vishant-art/ui-change-pipeline ~/.claude/skills/ui-change-pipeline
```

Start a new Claude Code session and the skill loads. To use it in one project only, clone it into that project's `.claude/skills/` folder.

## Needs

- `jq` for the checklist hook (`brew install jq` on macOS, `sudo apt install jq` on Debian or Ubuntu). Without it the hook prints nothing.
- `sh` and `git` for the commit gate. Works on macOS and Linux; on Windows use Git Bash or WSL.
- A design gate command for your repo that exits 0 when the checks pass. You write this; the skill does not ship one.
- Optional design skills it names (`dataviz`, `ux-motion`, `impeccable`, `web-design-guidelines`) or your own equivalents.

## First run

Test the hook with a fake edit before you add it to any settings file:

```bash
cd ~/.claude/skills/ui-change-pipeline
echo '{"tool_input":{"file_path":"src/app.css"}}' | sh scripts/ui-checklist-hook.sh
echo '{"tool_input":{"file_path":"server/api.py"}}' | sh scripts/ui-checklist-hook.sh
```

The first prints a JSON block with the 8-step UI checklist. The second prints nothing, because a `.py` file is not a UI file. Then in Claude Code, ask "redesign this page using the UI change pipeline" and it starts with the UX plan, not code.

## Inside

- `SKILL.md`: the method and the rules, with the reason for each.
- `scripts/`: helper scripts. Run any of them with `--help` first.
- `references/`: longer reference material the skill reads when needed.

## Use with care

Read the rules in SKILL.md and check what Claude produces before you use it. Example numbers are labelled as examples. Nothing here promises a result.

## Licence

MIT. See [LICENSE](LICENSE).
