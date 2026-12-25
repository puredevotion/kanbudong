#!/bin/sh
# secrets.sh BASE: fail when a commit after BASE adds a secret. Without a usable BASE it checks the last commit only.
# Not the whole history: the TURN login in packages/net is public by design, every browser needs it.
set -eu
version=8.30.1
sha256=551f6fc83ea457d62a0d98237cbad105af8d557003051f41f3e7ca7b3f2470eb

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
curl -sSfL -o "$tmp/gitleaks.tar.gz" \
	"https://github.com/gitleaks/gitleaks/releases/download/v$version/gitleaks_${version}_linux_x64.tar.gz"
echo "$sha256  $tmp/gitleaks.tar.gz" | sha256sum -c -
tar -xzf "$tmp/gitleaks.tar.gz" -C "$tmp" gitleaks

base=${1:-}
git cat-file -e "$base^{commit}" 2>/dev/null || base=HEAD~1
"$tmp/gitleaks" git --redact --no-banner --log-opts="$base..HEAD" .
