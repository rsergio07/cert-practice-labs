#!/usr/bin/env bash
set -uo pipefail
source "$(dirname "$0")/../../../lib.sh"
NS=node-notready
NODE=certlab-worker2
echo "Verifying task 06 on node $NODE"
ready=$(kubectl get node $NODE -o jsonpath='{.status.conditions[?(@.type=="Ready")].status}' 2>/dev/null)
check "Node $NODE is Ready (got ${ready:-unknown})" test "$ready" = True
check "Node $NODE is schedulable" test -z "$(kubectl get node $NODE -o jsonpath='{.spec.unschedulable}' 2>/dev/null)"
check "kubelet is running on $NODE" docker exec $NODE systemctl is-active --quiet kubelet
check "kubelet starts on boot on $NODE" docker exec $NODE systemctl is-enabled --quiet kubelet
check "Deployment ledger is available" kubectl -n $NS wait --for=condition=Available deploy/ledger --timeout=60s
n=$(kubectl -n $NS get pods -l app=ledger --field-selector spec.nodeName=$NODE,status.phase=Running -o name 2>/dev/null | wc -l | tr -d ' ')
check "2 ledger Pods run on $NODE (got $n)" test "$n" -eq 2
pod=$(kubectl -n $NS get pods -l app=ledger --field-selector spec.nodeName=$NODE -o name 2>/dev/null | head -1)
check "kubectl logs works for a Pod on $NODE" bash -c "test -n '$pod' && kubectl -n $NS logs $pod --tail=1"
summary
