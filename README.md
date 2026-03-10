# use-hln-api

`use-hln-api` is an agent skill for working with the Hyperliquid Names API & HyperEVM integration flows.

## Hyperliquid Names

Hyperliquid Names is a protocol for issuing & managing `.hl` names on HyperEVM. It supports:

- Forward resolution: name -> address
- Reverse resolution / primary names: address -> name
- Profile and data records
- Third-party minting flows via the HL Names API

## What This Skill Is For

This skill helps an agent:

- Resolve `.hl` names and reverse-resolve addresses
- Fetch profiles, records, expiry, images, and owner/list queries
- Interpret HL Names API validation and error behavior
- Assist with HyperEVM dApp integration and mint-pass preparation

## What’s In This Repo

- `skills/use-hln-api/`: canonical Claude-compatible skill source
- `SKILL.md`: generated root copy for Codex compatibility
- `references/`: generated root reference copies for Codex compatibility
- `agents/openai.yaml`: Codex/OpenAI skill metadata
- `.claude-plugin/plugin.json`: Claude plugin metadata
- `scripts/sync-codex-skill.sh`: checks for drift & syncs canonical Claude skill files into the Codex root layout only when needed

## Install / Use

### Codex CLI

Codex uses skills from `~/.codex/skills/<skill-name>`.

```bash
mkdir -p ~/.codex/skills
cp -R . ~/.codex/skills/use-hln-api
```

Restart Codex after installing.

For maintainers: Codex reads the root `SKILL.md` and `references/`, which are generated from `skills/use-hln-api/` via `scripts/sync-codex-skill.sh`.

### Claude Code CLI

This repo now includes the minimal Claude plugin wrapper:

- `.claude-plugin/plugin.json`
- `skills/use-hln-api/`

Use the repo as a Claude plugin/project and Claude can load the skill from `skills/use-hln-api/`.

### Gemini CLI

TODO