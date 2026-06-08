# Installing Impeccable skills

[Impeccable](https://impeccable.style) ships a set of AI-harness "skills" (for
Claude Code, Cursor, etc.) via its CLI:

```bash
npx impeccable skills install
```

The CLI itself comes from the npm registry, but the **skill bundle is
downloaded at runtime** from:

```
https://impeccable.style/api/download/bundle/universal
```

That second step is what fails inside a restricted Claude Code on the web
session — see [Network access](#network-access) below.

## Quick start

From the repo root:

```bash
scripts/install-impeccable-skills.sh
```

This wrapper:

1. Pre-checks that `impeccable.style` is reachable and fails fast with a clear
   message if a network policy is blocking it.
2. Runs the official installer non-interactively, pinned to the `.claude`
   provider, so skills land in `.claude/skills/`.
3. Prints the `git add` / `git commit` commands to persist the result.

Options:

```bash
# Reinstall over an existing copy
scripts/install-impeccable-skills.sh --force

# Pin or float the CLI version (default: 2.3.2)
IMPECCABLE_VERSION=latest scripts/install-impeccable-skills.sh
```

After it succeeds, commit the generated skills so every analyst gets them with
the marketplace:

```bash
git add .claude/skills
git commit -m "Add impeccable skills (v2.3.2)"
```

## Network access

Outbound access in a Claude Code on the web session is governed by the
environment's **network policy** (chosen when the environment was created). If
`impeccable.style` is not on the allowlist, the bundle download returns:

```
HTTP/2 403
x-deny-reason: host_not_allowed
Host not in allowlist
```

This is a proxy block, not a problem with Impeccable's servers, and retrying
will not get past it. You have two ways forward.

### Option A — Allow the host, then install in-session

1. Open the environment's settings in the Claude Code web UI and edit its
   **network policy**.
2. Add the host **`impeccable.style`** to the allowlist. (The npm registry,
   `registry.npmjs.org`, must also be reachable so `npx` can fetch the CLI —
   it usually already is.)
3. Re-run `scripts/install-impeccable-skills.sh`.

Docs on how environments and network policies work:
<https://code.claude.com/docs/en/claude-code-on-the-web>

### Option B — Install elsewhere, commit the result

On a machine or session where `impeccable.style` is reachable (e.g. your local
laptop, or a session created with an unrestricted egress policy):

```bash
git clone <this-repo>
cd eweb-cowork-plugins
scripts/install-impeccable-skills.sh
git add .claude/skills
git commit -m "Add impeccable skills"
git push
```

The committed `.claude/skills/` directory then travels with the repo, so no
analyst needs network access to `impeccable.style` to get the skills.

## Keeping skills up to date

The same CLI updates an existing install:

```bash
npx impeccable skills update
```

Run it in an environment where `impeccable.style` is reachable, then commit the
changes under `.claude/skills/`.
