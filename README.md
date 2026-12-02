# cert-practice-labs

Timed, exam-style practice tasks for cloud native certifications, with an automatic grader. Every task runs on a local [kind](https://kind.sigs.k8s.io/) cluster.

Watch the walkthroughs on [Reliability Bench](https://www.youtube.com/@reliabilitybench).

> Independent practice material. Not affiliated with or endorsed by the Linux Foundation, CNCF, or any certification body. Tasks are original and written from the public exam curricula. They are not real exam questions.

## Requirements

Docker (2 CPUs, 4 GB), kind, kubectl, make. Everything is open source.

## Use

```bash
make cluster                                   # 3-node kind cluster, private kubeconfig
export KUBECONFIG=$PWD/.kubeconfig
make list
make setup  TASK=cka/01-service-no-endpoints   # creates the broken state
# read tasks/cka/01-service-no-endpoints/task.md, start a timer, solve it
make verify TASK=cka/01-service-no-endpoints   # PASS / FAIL per check
make reset  TASK=cka/01-service-no-endpoints   # try again from scratch
make clean                                     # delete the cluster
```

Try the task before you open `solution.md`.

## Tasks

| Cert | Task | Time |
| --- | --- | ---: |
| CKA | 01 A Service with no endpoints | 7 min |
| CKA | 02 Replicas stuck in Pending | 8 min |
| CKA | 03 A Pod stuck waiting for its volume | 6 min |
| CKA | 04 A ServiceAccount that can't list Pods | 6 min |
| CKA | 05 Only the frontend may call the API | 7 min |
| CKA | 06 A worker node that went NotReady | 7 min |
