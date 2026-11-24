SHELL := /bin/bash
KUBECONFIG := $(CURDIR)/.kubeconfig
export KUBECONFIG
TASK ?=

.PHONY: preflight cluster setup verify reset clean list

preflight:
	@for t in docker kind kubectl; do command -v $$t >/dev/null || { echo "missing: $$t"; exit 1; }; done
	@docker info >/dev/null 2>&1 || { echo "Docker is not running"; exit 1; }
	@echo "preflight OK"

cluster: preflight
	@kind get clusters 2>/dev/null | grep -qx certlab || kind create cluster --config kind.yaml --kubeconfig $(KUBECONFIG)
	@kubectl wait --for=condition=Ready nodes --all --timeout=180s
	@echo "export KUBECONFIG=$(KUBECONFIG)"

list:
	@ls -1 tasks/*/ | sed '/^$$/d'

setup:
	@test -n "$(TASK)" || { echo "usage: make setup TASK=cka/01-service-no-endpoints"; exit 1; }
	@bash tasks/$(TASK)/setup.sh

verify:
	@test -n "$(TASK)" || { echo "usage: make verify TASK=cka/01-service-no-endpoints"; exit 1; }
	@bash tasks/$(TASK)/verify.sh

reset:
	@test -n "$(TASK)" || { echo "usage: make reset TASK=..."; exit 1; }
	@kubectl delete namespace "$$(basename $(TASK) | cut -d- -f2-)" --ignore-not-found --wait=true
	@bash tasks/$(TASK)/setup.sh

clean:
	@kind delete cluster --name certlab --kubeconfig $(KUBECONFIG)
	@rm -f $(KUBECONFIG)
