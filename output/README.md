<div align="center">

# rtk (Rust Token Killer)

**Command output filter that cuts the tokens AI coding agents spend on shell output.**

![GitHub Release](https://img.shields.io/github/v/release/rtk-ai/rtk?display_name=tag)
![GitHub License](https://img.shields.io/github/license/rtk-ai/rtk)

</div>

## About

rtk sits between an AI coding agent and the shell. It runs common development
commands (git, gh, cargo, npm, pnpm, pytest, go, docker, kubectl, aws and 100+
more) and compresses their output before it reaches the model's context,
typically by 60-90%.

`rtk init -g` sets it up for your user account: it installs a hook or plugin
for Claude Code, GitHub Copilot, Cursor, Gemini CLI, Codex, OpenCode and other
agents (or a rules file for the ones without hooks), after which the agent's
commands are rewritten to their `rtk` equivalents automatically. `rtk gain`
shows the tokens saved, `rtk bypass <cmd>` runs one command unfiltered.

**The command is `rtk`, the package is `rtk-oss`.**

## Edition

This package is upstream's Apache-2.0 edition (`rtk-oss`): every hook and
command filter, without the BUSL-1.1 pipeline engine, so `rtk pipeline` is not
available. Hooks, scripts and agent config are the same as with the full
edition, which upstream ships as a separate download; the two cannot be
installed together.

The optional `rtk-proxy` daemon (BUSL-1.1) is not part of this package. If you
say yes when `rtk init -g` offers it, rtk downloads it into your home directory
and verifies its checksum.

Telemetry is off unless you opt in (`rtk telemetry`). There is no self-updater:
updates come through apt.

**[Read the documentation](https://www.rtk-ai.app/docs/)**
