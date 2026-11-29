#!/usr/bin/env bash
#
# deploy.sh - deploy a static website to every host in the inventory.
#
# Usage:   ./deploy.sh <zip-url> <artifact-name>
# Example: ./deploy.sh https://example.com/mysite.zip mysite
#
# Env:     SSH_USER   remote user with passwordless sudo (default: ibrahim)
#          INVENTORY  path to host list (default: inventory next to this script)

set -uo pipefail   # no -e: one failed host must not stop the others

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SSH_USER="${SSH_USER:-ibrahim}"
INVENTORY="${INVENTORY:-$SCRIPT_DIR/inventory}"
SETUP_SCRIPT="$SCRIPT_DIR/websetup.sh"
SSH_OPTS=(-o BatchMode=yes -o ConnectTimeout=5)

usage() {
    echo "Usage: $0 <zip-url> <artifact-name>" >&2
    exit 1
}

[[ $# -eq 2 ]] || usage
URL="$1"
ART_NAME="$2"

[[ -f "$INVENTORY" ]]    || { echo "ERROR: inventory not found: $INVENTORY" >&2; exit 1; }
[[ -f "$SETUP_SCRIPT" ]] || { echo "ERROR: websetup.sh not found: $SETUP_SCRIPT" >&2; exit 1; }

failed=()
ok=0

# Read the inventory line by line; skip blank lines and # comments.
# "< /dev/null" on ssh stops it from eating the rest of the inventory via stdin.
while read -r host _; do
    [[ -z "$host" || "$host" == \#* ]] && continue

    echo "############# deploying on $host #############"

    # Stream websetup.sh over ssh and run it with sudo - no file left on the host.
    # printf %q quotes the args safely for the remote shell.
    if ssh "${SSH_OPTS[@]}" "$SSH_USER@$host" \
        "sudo bash -s -- $(printf '%q ' "$URL" "$ART_NAME")" < "$SETUP_SCRIPT"; then
        echo ">>> $host: OK"
        ok=$((ok + 1))
    else
        echo ">>> $host: FAILED" >&2
        failed+=("$host")
    fi
    echo
done < "$INVENTORY"

echo "############# summary #############"
echo "succeeded: $ok"
if (( ${#failed[@]} > 0 )); then
    echo "failed:    ${failed[*]}" >&2
    exit 1
fi
