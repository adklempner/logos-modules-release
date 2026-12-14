#!/usr/bin/env bash
# Add a Logos module to this catalog: registers it as a git submodule
# under submodules/. Releases go through Jenkins (see "Releasing a module"
# in README.md); there is no per-module workflow to generate.
#
# Usage:
#   ./scripts/add-module.sh <git-url> [submodule-name] [branch]
#
# Examples:
#   ./scripts/add-module.sh https://github.com/me/my-cool-module
#   ./scripts/add-module.sh https://github.com/me/my-cool-module my-cool-module main
#
# After running:
#   - review `git status`
#   - add the module to the README table
#   - commit (.gitmodules, submodules/<name>) and open a PR to main;
#     Jenkins publishes the metadata.json version, signed, on merge

set -euo pipefail

cd "$(git rev-parse --show-toplevel)"

URL="${1:-}"
if [ -z "${URL}" ]; then
  echo "usage: $0 <git-url> [submodule-name] [branch]" >&2
  exit 2
fi

# Derive a default submodule directory name from the URL basename.
NAME="${2:-}"
if [ -z "${NAME}" ]; then
  NAME="$(basename "${URL%.git}")"
fi
BRANCH="${3:-}"

PATH_REL="submodules/${NAME}"

if [ ! -f ci/combined.Jenkinsfile ]; then
  echo "error: not a Logos catalog repo (no ci/combined.Jenkinsfile)" >&2
  exit 1
fi

if [ -e "${PATH_REL}" ]; then
  echo "error: ${PATH_REL} already exists" >&2
  exit 1
fi

echo "==> adding submodule ${NAME}"
if [ -n "${BRANCH}" ]; then
  git submodule add -b "${BRANCH}" "${URL}" "${PATH_REL}"
else
  git submodule add "${URL}" "${PATH_REL}"
fi

cat <<EOF

Done. Next, add ${NAME} to the README table, then:

  git add .gitmodules "${PATH_REL}" README.md
  git commit -m "Add ${NAME}"

and open a PR to main. On merge, Jenkins builds, signs and publishes
the version in its metadata.json. Later releases: a PR that bumps the
submodule commit and that version.
EOF
