#!/usr/bin/env bash
set -uo pipefail
source "$(dirname "$0")/../../../lib.sh"
NS=netpol-allow
URL=http://api.$NS.svc.cluster.local/
# reach <namespace> <pod>: one HTTP GET from an existing Pod, 3 s timeout
reach() { kubectl -n "$1" exec "$2" -- wget -q -O /dev/null -T 3 "$URL" >/dev/null 2>&1; }
echo "Verifying task 05 in namespace $NS"
check "Deployment api is available" kubectl -n $NS wait --for=condition=Available deploy/api --timeout=30s
ep=$(kubectl -n $NS get endpointslices -l kubernetes.io/service-name=api -o jsonpath='{.items[*].endpoints[*].addresses[0]}' 2>/dev/null)
check "Service api has an endpoint" test -n "$ep"
dd=$(kubectl -n $NS get networkpolicy default-deny -o jsonpath='{.spec.podSelector}|{.spec.policyTypes}|{.spec.ingress}' 2>/dev/null)
check "default-deny still selects every Pod and denies ingress (got ${dd:-missing})" test "$dd" = '{}|["Ingress"]|'
check "frontend/client reaches api on port 80" reach frontend client
check "sandbox/client is blocked" bash -c "! kubectl -n sandbox exec client -- wget -q -O /dev/null -T 3 $URL"
check "$NS/worker is blocked" bash -c "! kubectl -n $NS exec worker -- wget -q -O /dev/null -T 3 $URL"
summary
