#!/usr/bin/env bash
set -uo pipefail
source "$(dirname "$0")/../../../lib.sh"
NS=pvc-pending
echo "Verifying task 03 in namespace $NS"
default_sc=$(kubectl get storageclass -o jsonpath='{range .items[?(@.metadata.annotations.storageclass\.kubernetes\.io/is-default-class=="true")]}{.metadata.name}{end}')
phase=$(kubectl -n $NS get pvc ledger-data -o jsonpath='{.status.phase}' 2>/dev/null)
sc=$(kubectl -n $NS get pvc ledger-data -o jsonpath='{.spec.storageClassName}' 2>/dev/null)
size=$(kubectl -n $NS get pvc ledger-data -o jsonpath='{.spec.resources.requests.storage}' 2>/dev/null)
check "PVC ledger-data is Bound (got ${phase:-missing})" test "${phase:-}" = Bound
check "PVC uses the default StorageClass ${default_sc:-none} (got ${sc:-none})" test -n "$default_sc" -a "${sc:-}" = "$default_sc"
check "PVC requests 1Gi (got ${size:-none})" test "${size:-}" = 1Gi
claim=$(kubectl -n $NS get pod ledger -o jsonpath='{.spec.volumes[?(@.persistentVolumeClaim)].persistentVolumeClaim.claimName}' 2>/dev/null)
mpath=$(kubectl -n $NS get pod ledger -o jsonpath='{.spec.containers[0].volumeMounts[0].mountPath}' 2>/dev/null)
check "Pod ledger mounts ledger-data at /data (got ${claim:-none} at ${mpath:-none})" test "${claim:-}" = ledger-data -a "${mpath:-}" = /data
ready=$(kubectl -n $NS get pod ledger -o jsonpath='{.status.conditions[?(@.type=="Ready")].status}' 2>/dev/null)
check "Pod ledger is Ready (got ${ready:-none})" test "${ready:-}" = True
check "/data/ready exists inside the Pod" kubectl -n $NS exec ledger -- test -f /data/ready
summary
