# dietpowers

**Work in progress**

dietpowers is a Claude Code plugin that takes a piece of work from idea to merged code: a spec, a plan, then code written test first, with a hostile review of each. You make the decisions, one question at a time. It is opinionated, and tuned for the latest Opus models (`claude-opus-5-5` at time of writing).

It is built on [Superpowers](https://github.com/obra/superpowers) by [Jesse Vincent](https://blog.fsck.com) and [Prime Radiant](https://primeradiant.com/), by way of [superpowers-slim](https://github.com/tim-hub/superpowers-slim), a cut-down fork by [Tim Bai](https://tim.bai.uno/). The method and most of the skills started there. [Background](docs/background.md) covers why this fork exists, how it differs, and what changed in each skill.

## Install

```bash
/plugin marketplace add slowernet/dietpowers
/plugin install dietpowers
```

## Use

There is no session-start hook, so skills usually won't start on their own. Start a piece of work by typing the skill as a slash command, followed by what you want:

```
/dietpowers:brainstorm add a CSV export to the reports page
```

Each skill hands on to the next, and the flow asks before moving on after each review and after execution. Other steps can be started directly:

```
/dietpowers:adversarial-review the code on this branch against docs/dietpowers/2026-09-24-csv-export-plan.md
/dietpowers:find-root-cause the export test fails on empty reports
/dietpowers:triage-open-items
```

The first eight steps below run in order. The last four are for when you need them.

```
brainstorm                 purpose, research if it helps, design; spec written
adversarial-review (spec)  hostile review; you decide what matters; fix; one fix check
write-plan                 tasks: paths, interfaces, tests; no code
adversarial-review (plan)  hostile review; you decide what matters; fix; one fix check
execute-plan               one task at a time, test first
adversarial-review (code)  hostile review of the branch; you decide; fix; one fix check
prove-done                 fresh full run; each success criterion shown; spec changes listed
finish-branch              full suite green, then merge, PR or keep

find-root-cause            root cause, failing test, one fix at the source
handle-feedback            feedback from people, such as PR comments
update-spec                approved change to specified behavior, noted in the spec
triage-open-items          open items: group, match the backlog, file, keep or drop
```

## Why

I'm a grateful Superpowers user, but models have improved since late 2025, and parts of its workflow had started to slow me down. I wanted:

- Each skill to hand on to the next, so no step gets skipped.
- The spec to be kept up to date as decisions are made down the line.
- A hostile review of the spec and the plan, to catch mistakes before they reach the code.
- One decision at a time, with the reasoning alongside and room to push back, propose my own answer or pause.
- Prompts tuned for Claude Code and the newest Opus models.

## Changelog

- [0.2.0](https://github.com/slowernet/dietpowers/releases/tag/v0.2.0) (2026-12-23) makes questions easier to answer on first read
- [0.1.0](https://github.com/slowernet/dietpowers/releases/tag/v0.1.0) (2026-10-04) first release

## Contributing

See `AGENTS.md`. Run `bash tests/skills/check-skills.sh` after any skill edit.

To run the plugin from a local checkout, load it with `dev/`, which logs problems with the skills to `.dietpowers/problems.md` in the project you are working on:

```bash
claude --plugin-dir /path/to/dietpowers --plugin-dir /path/to/dietpowers/dev
```

## License

MIT, see `LICENSE`. The upstream projects keep their copyright.
