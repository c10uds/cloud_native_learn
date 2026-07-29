SHELL := /bin/bash
CLUSTER_NAME := cloud-native-lab
KIND_CONFIG := labs/00-environment/kind-config.yaml

.PHONY: help doctor bootstrap cluster-up cluster-down verify status validate labs

help:
	@echo 'Targets:'
	@echo '  make doctor       Check the Linux learning environment (no changes)'
	@echo '  make bootstrap    Show the Debian/Ubuntu installation plan'
	@echo '  make cluster-up   Create the local kind Kubernetes cluster'
	@echo '  make verify       Verify the Kubernetes cluster'
	@echo '  make status       Show nodes, pods and cluster info'
	@echo '  make cluster-down Delete the local kind cluster'
	@echo '  make validate     Run repository static checks'
	@echo '  make labs         Show the complete lab index'

doctor:
	@./scripts/doctor.sh

bootstrap:
	@./scripts/bootstrap-linux.sh

cluster-up:
	@command -v docker >/dev/null || { echo 'docker missing; inspect scripts/bootstrap-linux.sh'; exit 1; }
	@docker info >/dev/null 2>&1 || { echo 'Docker daemon unavailable or permission denied. Start Docker and re-login after joining the docker group.'; exit 1; }
	@command -v kind >/dev/null || { echo 'kind missing; inspect scripts/bootstrap-linux.sh'; exit 1; }
	@command -v kubectl >/dev/null || { echo 'kubectl missing; inspect scripts/bootstrap-linux.sh'; exit 1; }
	@kind get clusters 2>/dev/null | grep -qx '$(CLUSTER_NAME)' || kind create cluster --config $(KIND_CONFIG)
	@kubectl config use-context kind-$(CLUSTER_NAME) >/dev/null

verify:
	@kubectl cluster-info
	@kubectl wait --for=condition=Ready nodes --all --timeout=120s
	@kubectl get nodes -o wide
	@kubectl get pods -A

status:
	@kubectl cluster-info
	@kubectl get nodes -o wide
	@kubectl get pods -A

cluster-down:
	@kind delete cluster --name $(CLUSTER_NAME)

validate:
	@./scripts/validate-repo.sh

labs:
	@cat labs/README.md
