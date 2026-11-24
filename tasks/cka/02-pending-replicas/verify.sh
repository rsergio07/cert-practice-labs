#!/usr/bin/env bash
set -uo pipefail
source "$(dirname "$0")/../../../lib.sh"
NS=pending-replicas
echo "Verifying task 02 in namespace $NS"
check "replicas is still 3" sh -c "kubectl -n $NS get deploy reports -o jsonpath='{.spec.replicas}' | grep -qx 3"
ready=$(kubectl -n $NS get deploy reports -o jsonpath='{.status.readyReplicas}' 2>/dev/null)
check "3 replicas ready (got ${ready:-0})" test "${ready:-0}" = 3
check "nodeSelector workload=batch kept" sh -c "kubectl -n $NS get deploy reports -o jsonpath='{.spec.template.spec.nodeSelector.workload}' | grep -qx batch"
mem=$(kubectl -n $NS get deploy reports -o jsonpath='{.spec.template.spec.containers[0].resources.requests.memory}' 2>/dev/null)
mib() { case $1 in *Gi) echo $(( ${1%Gi} * 1024 ));; *Mi) echo ${1%Mi};; *Ki) echo $(( ${1%Ki} / 1024 ));; *) echo 0;; esac; }
check "memory request >= 64Mi (got ${mem:-none})" test "$(mib "${mem:-0}")" -ge 64
check "memory request fits a kind node (<= 1Gi)" test "$(mib "${mem:-0}")" -le 1024
check "no Pending Pods" sh -c "! kubectl -n $NS get pods --field-selector=status.phase=Pending -o name | grep -q ."
summary
