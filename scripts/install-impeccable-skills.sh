#!/usr/bin/env bash
#
# install-impeccable-skills.sh
#
# Fetches the Impeccable skills bundle and installs it into this repo's
# .claude/skills/ directory, so the compiled skills can be committed and
# distributed with the marketplace.
#
# This is a thin, reproducible wrapper around the official installer:
#     npx impeccable skills install
# It pins the provider to .claude, runs non-interactively, and fails fast
# with a clear message when impeccable.style is blocked by a network policy
# (the common failure inside a restricted Claude Code on the web session).
#
# Usage:
#     scripts/install-impeccable-skills.sh            # install into .claude
#     IMPECCABLE_VERSION=2.3.2 scripts/install-impeccable-skills.sh
#     scripts/install-impeccable-skills.sh --force    # reinstall over existing
#
# After it succeeds, review and commit the result:
#     git add .claude/skills && git commit -m "Add impeccable skills"

set -euo pipefail

HOST="impeccable.style"
# Pin a version for reproducibility; override with IMPECCABLE_VERSION=latest etc.
VERSION="${IMPECCABLE_VERSION:-2.3.2}"
PROVIDER=".claude"

# Resolve repo root from this script's location (works from any CWD).
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

echo "==> Installing impeccable skills into ${PROVIDER}/skills (version: ${VERSION})"
echo "    repo root: ${REPO_ROOT}"

# 1) Reachability preflight. The installer downloads the skill bundle from
#    https://impeccable.style/api/download/bundle/universal at runtime; if that
#    host is not on the environment's egress allowlist the download returns
#    403 (x-deny-reason: host_not_allowed). Detect that up front.
echo "==> Checking that ${HOST} is reachable..."
code="$(curl -fsS -o /dev/null -w '%{http_code}' "https://${HOST}/" 2>/dev/null || true)"
if [ "${code}" != "200" ]; then
  deny="$(curl -sS -D - -o /dev/null "https://${HOST}/" 2>/dev/null | tr -d '\r' | awk -F': ' 'tolower($1)=="x-deny-reason"{print $2}')"
  echo "ERROR: ${HOST} is not reachable (HTTP ${code:-no-response})." >&2
  if [ -n "${deny}" ]; then
    echo "       Proxy deny reason: ${deny}" >&2
  fi
  cat >&2 <<EOF

The Impeccable skill bundle is downloaded from https://${HOST} at install
time. This host appears to be blocked by the current network policy.

To proceed, do ONE of the following:
  1. Add "${HOST}" to this environment's network allowlist (Claude Code on
     the web: edit the environment's network policy), then re-run this script.
  2. Run this script on a machine / session where ${HOST} is reachable, then
     commit the generated ${PROVIDER}/skills/ directory.

See docs/impeccable-skills.md for details.
EOF
  exit 1
fi
echo "    ${HOST} is reachable."

# 2) Run the official installer non-interactively, pinned to .claude.
cd "${REPO_ROOT}"
echo "==> Running official installer..."
npx --yes "impeccable@${VERSION}" skills install -y --providers="${PROVIDER}" "$@"

echo
echo "==> Done. Review and commit the installed skills:"
echo "    git add ${PROVIDER}/skills"
echo "    git commit -m \"Add impeccable skills (v${VERSION})\""
