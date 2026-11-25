#!/usr/bin/env bash
set -uo pipefail
source "$(dirname "$0")/../../../lib.sh"
NS=service-no-endpoints
echo "Verifying task 01 in namespace $NS"
check "Deployment storefront still exists" kubectl -n $NS get deploy storefront
check "Service storefront still exists" kubectl -n $NS get svc storefront
ready=$(kubectl -n $NS get deploy storefront -o jsonpath='{.status.readyReplicas}' 2>/dev/null)
eps=$(kubectl -n $NS get endpointslices -l kubernetes.io/service-name=storefront \
  -o jsonpath='{range .items[*].endpoints[*]}{.conditions.ready}{"\n"}{end}' 2>/dev/null | grep -c true)
check "Service has one ready endpoint per ready Pod (${eps:-0}/${ready:-0})" test "${eps:-0}" -gt 0 -a "${eps:-0}" = "${ready:-0}"
check "Endpoint port is 80" sh -c "kubectl -n $NS get endpointslices -l kubernetes.io/service-name=storefront -o jsonpath='{.items[0].ports[0].port}' | grep -qx 80"
P=verify-curl-$(date +%s)
kubectl -n $NS run $P --restart=Never --image=curlimages/curl:8.11.1 --command -- sleep 120 >/dev/null 2>&1
kubectl -n $NS wait --for=condition=Ready pod/$P --timeout=60s >/dev/null 2>&1
code=$(kubectl -n $NS exec $P -- curl -s -o /dev/null -w '%{http_code}' -m 5 http://storefront.$NS 2>/dev/null)
kubectl -n $NS delete pod $P --grace-period=0 --force >/dev/null 2>&1
check "HTTP request returns 200 (got ${code:-none})" test "${code:-}" = 200
summary
