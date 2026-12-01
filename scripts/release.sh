#!/bin/sh
set -e

# This script lives in scripts/ but operates on files at the repository root
# (RELEASE-NOTES.md, packages/...). Move to the repo root and capture its
# absolute path, so both the script itself and the absolute paths embedded in
# the emitted command work no matter which directory it is invoked from (the
# emitted command runs in the caller's working directory, e.g. via `| sh`).
# CDPATH is cleared so that `cd` neither prints the directory to stdout (which
# would be piped into `sh`) nor moves into another tree found through CDPATH.
CDPATH='' cd -- "$(dirname -- "$0")/.."
ROOT=$(pwd)

# Fixed target repository. Hardcoded (not an overridable env var) so the value
# interpolated into the emitted command cannot be a vector for shell injection.
GH_REPO="fixpoint/kompira-v16-package"

# ROOT is also interpolated into the emitted command (inside double quotes), so
# reject paths with characters that could break the quoting or be expanded by
# `sh` (", $, `, \, newlines, ...). Spaces are allowed.
case "$ROOT" in
    *[!0-9A-Za-z._/\ +,:=@%~-]*)
        echo "ERROR: unsupported characters in the repository path: $ROOT" >&2
        exit 1 ;;
esac

if [ "$1" = "" ]; then
    echo "usage: $0 <version>" >&2
    echo "example: $0 1.6.13.post4" >&2
    exit 1
fi

VERSION="$1"

# Reject versions containing characters outside the expected set. VERSION is
# interpolated into the emitted command (run via `| sh`), so this also guards
# against shell injection and accidental quoting issues.
case "$VERSION" in
    *[!0-9A-Za-z._-]*)
        echo "ERROR: invalid version: $VERSION" >&2
        exit 1 ;;
esac

if ! command -v perl > /dev/null 2>&1; then
    echo "ERROR: perl is required to extract the release note" >&2
    exit 1
fi

TAG_NAME="v${VERSION}"
TITLE="Kompira Enterprise $TAG_NAME"
RELEASE_NOTE="$ROOT/RELEASE-NOTES.md"
# Version-scoped so that emitting commands for two versions before running
# them cannot make one release pick up the other's notes. VERSION has been
# validated above, so it is safe to embed in the file name.
RELEASE_NOTE_TMP="$ROOT/.RELEASE-NOTES-${VERSION}.md.tmp"
PACKAGE_FILE="$ROOT/packages/kompira-${VERSION}-bin.tar.gz"

# Check that the package file and the release note file exist.
if [ ! -f "$PACKAGE_FILE" ]; then
    echo "ERROR: Package file not found: $PACKAGE_FILE" >&2
    exit 1
fi
if [ ! -f "$RELEASE_NOTE" ]; then
    echo "ERROR: Release note file not found: $RELEASE_NOTE" >&2
    exit 1
fi

# Extract the release note for the specified version.
# Match from the version heading up to (but not including) the next separator
# line (a line of just "---", allowing trailing spaces, tabs or a CR of CRLF
# line endings) or EOF for the oldest entry; the lookahead keeps
# the separator out of the match, so only the trailing blank lines remain to be
# stripped. VERSION is exported so it is visible to perl as $ENV{VERSION}.
export VERSION
if ! perl -0777 -ne '
  if (/^## Ver\.\Q$ENV{VERSION}\E .*?(?=^---[ \t\r]*$|\z)/sm) {
    my $match = $&;
    $match =~ s/\s+\z//;
    print $match, "\n";
  }
' "$RELEASE_NOTE" > "$RELEASE_NOTE_TMP"; then
    echo "ERROR: Failed to extract the release note from $RELEASE_NOTE" >&2
    rm -f "$RELEASE_NOTE_TMP"
    exit 1
fi

# perl matches the version heading literally (\Q...\E), so empty output means
# the requested version is not present in the release note.
if [ ! -s "$RELEASE_NOTE_TMP" ]; then
    echo "ERROR: Release note for version $VERSION not found in $RELEASE_NOTE" >&2
    rm -f "$RELEASE_NOTE_TMP"
    exit 1
fi

# The release notes come from this working tree, but `gh release create`
# creates the tag at the head of the default branch (main) on GitHub. Warn (on
# stderr only, so the emitted command stays clean) when they may differ, e.g.
# when main has not been pushed yet or RELEASE-NOTES.md has local changes. This
# runs after the extraction so that a failing run does not access the network.
# Only the top of a git working tree is compared: a copy inside another
# repository would otherwise be compared with that repository's HEAD.
# (--is-inside-work-tree prints "false" with status 0 inside .git or a bare
# repository, so its output is checked rather than its status.)
if [ "$(git rev-parse --is-inside-work-tree 2> /dev/null)" = true ] &&
        [ -z "$(git rev-parse --show-prefix 2> /dev/null)" ]; then
    LOCAL_HEAD=$(git rev-parse --verify -q HEAD || true)
    if [ -z "$LOCAL_HEAD" ]; then
        echo "WARNING: this working tree has no commit; skipped comparing it with main of $GH_REPO" >&2
    else
        # Never prompt for credentials (e.g. if the repository became private),
        # and give up on a stalled transfer. http.lowSpeed* does not cover
        # connecting (an unreachable proxy waits about 2 minutes), so the whole
        # command is also limited to 20 seconds where timeout(1) is available.
        REMOTE_MAIN=$(
            export GIT_TERMINAL_PROMPT=0
            set -- git -c http.lowSpeedLimit=1000 -c http.lowSpeedTime=10 \
                ls-remote "https://github.com/${GH_REPO}.git" refs/heads/main
            if command -v timeout > /dev/null 2>&1; then
                set -- timeout 20 "$@"
            fi
            "$@" 2> /dev/null | cut -f1
        )
        if [ -z "$REMOTE_MAIN" ]; then
            echo "WARNING: could not check main of $GH_REPO (network?); skipped comparing HEAD with it" >&2
        elif [ "$LOCAL_HEAD" != "$REMOTE_MAIN" ]; then
            echo "WARNING: HEAD ($LOCAL_HEAD) is not main of $GH_REPO ($REMOTE_MAIN)." >&2
            echo "WARNING: the tag is created at main on GitHub, while the notes come from this working tree." >&2
        fi
        if ! git diff --quiet HEAD -- RELEASE-NOTES.md 2> /dev/null; then
            echo "WARNING: RELEASE-NOTES.md has uncommitted changes" >&2
        fi
    fi
else
    echo "WARNING: $ROOT is not the top of a git working tree; skipped checking it against main of $GH_REPO" >&2
fi

# Create the release on GitHub and upload the package file in one step
# (attaching the asset to `release create` avoids a published release that is
# momentarily missing its binary).
printf '%s\n' "gh release create \"$TAG_NAME\" \"$PACKAGE_FILE\" --title \"$TITLE\" --notes-file \"$RELEASE_NOTE_TMP\" --repo \"$GH_REPO\""
