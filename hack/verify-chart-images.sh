#!/usr/bin/env bash
set -euo pipefail
chart=secret-operator
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
for version in 0.0.0-dev 0.5.0-dev 0.5.0; do
  helm package "deploy/helm/$chart" --destination "$tmp" --version "$version" --app-version "$version"
  package="$tmp/$chart-$version.tgz"
  rendered=$(helm template audit "$package" --kube-version 1.35.8)
  grep -Fq "image: \"quay.io/zncdatadev/tools:1.0.0-kubedoop$version\"" <<<"$rendered"
  test "$(grep -Fc "image: \"quay.io/zncdatadev/secret-csi-driver:$version\"" <<<"$rendered")" -eq 2
  if [[ $version == 0.5.0 ]] && grep -Eq 'image: .*-dev' <<<"$rendered"; then
    echo "Release depends on a development image" >&2
    exit 1
  fi
done
override=$(helm template audit "$package" --kube-version 1.35.8 --is-upgrade \
  --set-string postInstall.checkDaemonSet.image=example.org/tools:custom,image.csiDriver.tag=custom)
grep -Fq 'image: "example.org/tools:custom"' <<<"$override"
test "$(grep -Fc 'image: "quay.io/zncdatadev/secret-csi-driver:custom"' <<<"$override")" -eq 2
