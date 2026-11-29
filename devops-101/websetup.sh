#!/usr/bin/env bash
#
# websetup.sh - install Apache and publish a static website from a zip.
# Works on RHEL/CentOS (dnf/yum, httpd) and Debian/Ubuntu (apt-get, apache2).
#
# Usage: sudo ./websetup.sh <zip-url> <artifact-name>
#   The zip must contain a top-level folder named <artifact-name>.

set -euo pipefail

# ---------- 1. arguments and checks ----------
if [[ $# -ne 2 ]]; then
    echo "Usage: $0 <zip-url> <artifact-name>" >&2
    exit 1
fi
URL="$1"
ART_NAME="$2"
WEBROOT="/var/www/html"

if [[ $EUID -ne 0 ]]; then
    echo "ERROR: must run as root (use sudo)" >&2
    exit 1
fi

# Temp dir with a unique name, always removed on exit - even on failure.
TEMPDIR="$(mktemp -d /tmp/webfiles.XXXXXX)"
trap 'rm -rf "$TEMPDIR"' EXIT

echo "URL:      $URL"
echo "ART_NAME: $ART_NAME"

# ---------- 2. detect package manager and install ----------
if command -v dnf &>/dev/null || command -v yum &>/dev/null; then
    echo "RHEL family detected - installing httpd"
    SVC="httpd"
    PKG_MGR="$(command -v dnf || command -v yum)"
    "$PKG_MGR" install -y -q httpd wget unzip
elif command -v apt-get &>/dev/null; then
    echo "Debian family detected - installing apache2"
    SVC="apache2"
    export DEBIAN_FRONTEND=noninteractive
    apt-get update -qq
    apt-get install -y -qq apache2 wget unzip
else
    echo "ERROR: unsupported OS (no dnf/yum/apt-get)" >&2
    exit 1
fi

systemctl enable --now "$SVC"

# Open port 80 if firewalld is running (CentOS/RHEL).
if systemctl is-active --quiet firewalld; then
    firewall-cmd --permanent --add-service=http
    firewall-cmd --reload
fi

# ---------- 3. download and publish ----------
wget -q -O "$TEMPDIR/$ART_NAME.zip" "$URL"
unzip -o -q "$TEMPDIR/$ART_NAME.zip" -d "$TEMPDIR"

if [[ ! -d "$TEMPDIR/$ART_NAME" ]]; then
    echo "ERROR: zip does not contain folder '$ART_NAME'" >&2
    exit 1
fi

# Clean deploy: remove the old site, copy the new one.
rm -rf "${WEBROOT:?}"/*
cp -r "$TEMPDIR/$ART_NAME"/. "$WEBROOT"/

# Fix SELinux labels on RHEL (no-op elsewhere).
command -v restorecon &>/dev/null && restorecon -R "$WEBROOT"

# Static files need no restart - Apache reads them on each request.

# ---------- 4. verify ----------
systemctl is-active --quiet "$SVC" || { echo "ERROR: $SVC is not running" >&2; exit 1; }
if command -v curl &>/dev/null; then
    curl -fsS -o /dev/null http://localhost/ && echo "Site is up on $(hostname)"
fi
