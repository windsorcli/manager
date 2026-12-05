#!/usr/bin/env bash
#
# probes.test.sh - Assert the distribution StatefulSet probes: httpGet /v2/ by default,
# tcpSocket on 5000 with the auth component, because /v2/ answers 401 under htpasswd.

set -euo pipefail

DIR=$(cd "$(dirname "$0")" && pwd)
ADDON=$(cd "$DIR/../../.." && pwd)
WORK=$(mktemp -d "$ADDON/.probetest.XXXXXX")
trap 'rm -rf "$WORK"' EXIT

# Build the install tier with the distribution component, plus any further components
# given as paths relative to the install tier. The overlay sits beside install/, not
# inside it, so kustomize does not see a cycle.
render() {
  local name=$1
  shift
  mkdir -p "$WORK/$name"
  {
    echo "apiVersion: kustomize.config.k8s.io/v1beta1"
    echo "kind: Kustomization"
    echo "resources:"
    echo "  - ../../install"
    echo "components:"
    echo "  - ../../install/distribution"
    for c in "$@"; do echo "  - ../../install/$c"; done
  } >"$WORK/$name/kustomization.yaml"
  kustomize build --load-restrictor LoadRestrictionsNone "$WORK/$name"
}

probe() {
  yq "select(.kind == \"StatefulSet\") | .spec.template.spec.containers[0].$2 | $3" <<<"$1"
}

fail=0
expect() {
  if [ "$2" != "$3" ]; then
    echo "FAIL: $1: got '$2', want '$3'" >&2
    fail=1
  else
    echo "ok: $1"
  fi
}

base=$(render base)
auth=$(render auth distribution/auth)

for p in readinessProbe livenessProbe; do
  expect "default $p uses httpGet /v2/" "$(probe "$base" "$p" '.httpGet.path')" "/v2/"
  expect "default $p has no tcpSocket" "$(probe "$base" "$p" '.tcpSocket')" "null"
  expect "auth $p uses tcpSocket 5000" "$(probe "$auth" "$p" '.tcpSocket.port')" "5000"
  expect "auth $p has no httpGet" "$(probe "$auth" "$p" '.httpGet')" "null"
done

exit "$fail"
