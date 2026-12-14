# HANDOFF: s-ide — wip/s-ide

## What this is
Six unpushed commits on local main:
- d766dcc AGENTS.md: correct the stale round-1 pointer to round-4-parked
- 06f3d2b opencode.json: switch bash permissions from denylist to allowlist
- e579203 opencode.json: deny instead of ask; pin model and small_model
- b0a14d9 opencode.json: deny paths outside the repo; deny edits to ../*
- 5d52c1d just check: tests, self-check, compile, and a guard that the run changed nothing
- 1173aed plans.graph.json: regenerate from the Vault (2026-11-30)

## Where it stands
Complete, committed, working tree was clean. This is mostly OpenCode sandboxing/policy
hardening (deny-by-default bash, path containment) plus a regenerated plans graph.

## Next steps
Review and merge via PR; the opencode.json tightening looks intentional and sequential
(three commits narrowing permissions step by step) — keep that order if cherry-picking.

## Only this machine can do
Nothing noted for this branch.
