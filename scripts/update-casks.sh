#!/usr/bin/env bash
# Points every cask at the latest stable release of its app: version, and SHA-256 of the disk
# image as GitHub reports it. The repository and the file name come from the cask's `url`.
# Needs `gh`. A cask that cannot be updated is reported and left alone; the others still are.
set -uo pipefail
cd "$(dirname "$0")/.."

failed=0
for cask in Casks/*.rb; do
  url="$(sed -nE 's/^  url "([^"]+)".*/\1/p' "$cask")"
  current="$(sed -nE 's/^  version "([^"]+)"/\1/p' "$cask")"
  if [[ ! "$url" =~ ^https://github\.com/([^/]+/[^/]+)/releases/download/[^/]+/(.+)$ ]]; then
    echo "::error file=$cask::the url is not a GitHub release file"
    failed=1
    continue
  fi
  repo="${BASH_REMATCH[1]}"
  file="${BASH_REMATCH[2]}"
  if ! tag="$(gh release view --repo "$repo" --json tagName --jq .tagName)"; then
    echo "::error file=$cask::cannot read the latest release of $repo"
    failed=1
    continue
  fi
  version="${tag#v}"
  asset="${file//'#{version}'/$version}"
  sha="$(gh release view "$tag" --repo "$repo" --json assets --jq ".assets[] | select(.name == \"$asset\") | .digest")"
  sha="${sha#sha256:}"
  if [[ ! "$version" =~ ^[0-9]+(\.[0-9]+)+$ || ! "$sha" =~ ^[0-9a-f]{64}$ ]]; then
    echo "::error file=$cask::no usable $asset in the latest release of $repo ($version)"
    failed=1
    continue
  fi
  sed -E "s/^  version \".*\"/  version \"$version\"/; s/^  sha256 \".*\"/  sha256 \"$sha\"/" "$cask" >"$cask.new"
  if cmp -s "$cask" "$cask.new"; then
    rm "$cask.new"
    echo "$cask: $current, up to date"
  else
    cat "$cask.new" >"$cask"
    rm "$cask.new"
    echo "$cask: $current -> $version"
  fi
done
exit "$failed"
