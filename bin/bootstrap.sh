#!/usr/bin/env bash

# Synopsis:
# Bootstrap a CodeMirror grammar repo

# Example:
# LANGUAGE=Ruby SLUG=ruby bin/bootstrap.sh
# LANGUAGE="Common Lisp" SLUG=common-lisp bin/bootstrap.sh
#
# The code names the language with a camelCase identifier made from the slug
# (common-lisp becomes commonLisp). If the slug starts with a digit, set
# IDENTIFIER as well, for example IDENTIFIER=eighth for 8th.

set -euo pipefail

scriptname="${0}"

help_and_exit() {
    echo >&2 "Create a CodeMirror grammar repository for a track."
    echo >&2 "Usage: LANGUAGE=<language> SLUG=<slug> [IDENTIFIER=<camelCaseName>] ${scriptname}"
    exit 1
}

die() { echo >&2 "$*"; exit 1; }

required_tool() {
    command -v "$1" >/dev/null 2>&1 ||
        die "$1 is required but not installed. Please install it and make sure it's in your PATH."
}

# If any required arguments is missing, print the usage and exit
if [ -z "${LANGUAGE:-}" ] || [ -z "${SLUG:-}" ]; then
    help_and_exit
fi

required_tool gh
required_tool jq
required_tool perl

# common-lisp becomes commonLisp
IDENTIFIER="${IDENTIFIER:-$(printf '%s' "${SLUG}" | perl -pe 's/-(\w)/\u$1/g')}"
[[ "${IDENTIFIER}" =~ ^[A-Za-z_][A-Za-z0-9_]*$ ]] ||
    die "\"${IDENTIFIER}\" is not a valid identifier. Set IDENTIFIER to a camelCase name for the language."
export LANGUAGE SLUG IDENTIFIER

ORG="exercism"
REPO="${ORG}/codemirror-lang-${SLUG}"

# Create clone of this repo with track slug and name replaced
REPO_DIR=$(mktemp -d)
cp -a . "${REPO_DIR}"
cd "${REPO_DIR}" || die "Failed to cd to ${REPO_DIR}"

# perl works the same on macOS and Linux, where sed -i differs. Reading the
# values from the environment keeps characters such as / or + in a name safe.
for file in $(git grep --files-with-matches -e replace-this-with-the-track -e replaceThisWithTheTrackSlug); do
    perl -pi -e 's/replace-this-with-the-track-slug/$ENV{SLUG}/g; s/replace-this-with-the-track-name/$ENV{LANGUAGE}/g; s/replaceThisWithTheTrackSlug/$ENV{IDENTIFIER}/g' "${file}"
done

rm -rf bin
rm -rf .git
mv TRACK_README.md README.md
git init
git add .
git commit -am "Initial commit"
gh repo create "${REPO}" --public --push --source=.

# Disable merge commits and rebase merges
gh api --method PATCH "/repos/${REPO}" -f "allow_merge_commit=false" -f "allow_rebase_merge=false"

# Update team permissions
gh api --method PUT "/orgs/${ORG}/teams/maintainers-admin/repos/${REPO}" -f "permission=maintain"
gh api --method PUT "/orgs/${ORG}/teams/guardians/repos/${REPO}" -f "permission=push"
gh api --method PUT "/orgs/${ORG}/teams/${SLUG}/repos/${REPO}" -f "permission=push"

# Create ruleset for default branch
jq -n '{name: "Default branch", target: "branch", enforcement: "active", conditions: {ref_name: {include: ["~DEFAULT_BRANCH"], exclude:[]}}, rules:[{type: "pull_request", parameters: {dismiss_stale_reviews_on_push: false, require_code_owner_review: true,require_last_push_approval: false, required_approving_review_count: 0, required_review_thread_resolution: false}}], "bypass_actors":[{"actor_id": 1, "actor_type": "OrganizationAdmin", "bypass_mode": "always"}]}' | gh api --method POST "/repos/${REPO}/rulesets" --input -
