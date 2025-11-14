PROJECT_ROOT := $(shell pwd)

FRONTEND_DOCKERFILE := frontend/Dockerfile
BACKEND_DOCKERFILE  := backend/Dockerfile

DEV_PORT := 8081
DEV_API_PORT := 6445
PROD_PORT := 8082
PROD_API_PORT := 7445
NGINX_PORT := 80

FRONTEND_IMAGE := caveo-frontend
BACKEND_IMAGE  := caveo-backend
IMAGE_TAG      := prod

REGISTRY_NAME   := caveo-registry.localhost
REGISTRY_PORT   := 5001
REGISTRY_HOST   := localhost:$(REGISTRY_PORT)
REGISTRY_PREFIX := $(REGISTRY_HOST)

K8S_NAMESPACE := app
DEV_CONTEXT   := k3d-dev
PROD_CONTEXT  := k3d-prod

TF_DIR := Terraform

YELLOW := \033[1;33m
PURPLE := \033[1;35m
GREEN := \033[0;32m
BOLD   := \033[1m
RESET := \033[0m

.PHONY: help
help:
	@echo ""
	@echo "$(BOLD)$(YELLOW)Comandos make:$(RESET)\n"
	@echo "  $(BOLD)$(PURPLE)docker-build              $(GREEN)Compilar imagens Docker frontend + backend$(RESET)"
	@echo "  $(BOLD)$(PURPLE)docker-build-frontend     $(GREEN)Compilar imagem frontend$(RESET)"
	@echo "  $(BOLD)$(PURPLE)docker-build-backend      $(GREEN)Compilar imagem backend$(RESET)"
	@echo ""
	@echo "  $(BOLD)$(PURPLE)tf-init                   $(GREEN)Inicializar Terraform$(RESET)"
	@echo "  $(BOLD)$(PURPLE)tf-apply                  $(GREEN)Aplicar Terraform (cria Postgres, clusters k3d, registro)$(RESET)"
	@echo "  $(BOLD)$(PURPLE)tf-destroy                $(GREEN)Destruir recursos Terraform$(RESET)"
	@echo ""
	@echo "  $(BOLD)$(PURPLE)k3d-import-dev            $(GREEN)Importar imagens no cluster dev (Opcao A)$(RESET)"
	@echo "  $(BOLD)$(PURPLE)k3d-import-prod           $(GREEN)Importar imagens no cluster prod (Opcao A)$(RESET)"
	@echo ""
	@echo "  $(BOLD)$(PURPLE)docker-push-registry      $(GREEN)Marcar e enviar imagens ao registro k3d local (Opcao B)$(RESET)"
	@echo ""
	@echo "  $(BOLD)$(PURPLE)helm-dev-import           $(GREEN)Deploy no DEV usando imagens importadas (Opcao A)$(RESET)"
	@echo "  $(BOLD)$(PURPLE)helm-prod-import          $(GREEN)Deploy no PROD usando imagens importadas (Opcao A)$(RESET)"
	@echo ""
	@echo "  $(BOLD)$(PURPLE)helm-dev-registry         $(GREEN)Deploy no DEV usando imagens do registro (Opcao B)$(RESET)"
	@echo "  $(BOLD)$(PURPLE)helm-prod-registry        $(GREEN)Deploy no PROD usando imagens do registro (Opcao B)$(RESET)"
	@echo ""
	@echo "  $(BOLD)$(PURPLE)kubectl-dev-pods          $(GREEN)Listar pods no cluster DEV$(RESET)"
	@echo "  $(BOLD)$(PURPLE)kubectl-prod-pods         $(GREEN)Listar pods no cluster PROD$(RESET)"
	@echo ""

.PHONY: dot-env
dot-env:
	cp .env.example backend/.env
	cp .env.example frontend/.env

.PHONY: docker-build-frontend
docker-build-frontend:
	docker build \
	  --no-cache \
	  -f $(FRONTEND_DOCKERFILE) \
	  -t $(FRONTEND_IMAGE):$(IMAGE_TAG) \
	  --target prod \
	  .

.PHONY: docker-build-backend
docker-build-backend:
	docker build \
	  --no-cache \
	  -f $(BACKEND_DOCKERFILE) \
	  -t $(BACKEND_IMAGE):$(IMAGE_TAG) \
	  .

.PHONY: docker-build
docker-build: docker-build-frontend docker-build-backend

.PHONY: docker-clean
docker-clean:
	docker rmi -f $(FRONTEND_IMAGE):$(IMAGE_TAG) || true
	docker rmi -f $(BACKEND_IMAGE):$(IMAGE_TAG) || true
	docker rmi -f $(REGISTRY_PREFIX)/$(FRONTEND_IMAGE):$(IMAGE_TAG) || true
	docker rmi -f $(REGISTRY_PREFIX)/$(BACKEND_IMAGE):$(IMAGE_TAG) || true
	docker system prune -a --volumes -f

.PHONY: tf-init
tf-init:
	cd $(TF_DIR) && terraform init

.PHONY: tf-format
tf-format:
	cd $(TF_DIR) && terraform fmt

.PHONY: tf-validate
tf-validate:
	cd $(TF_DIR) && terraform validate

.PHONY: tf-plan
tf-plan:
	cd $(TF_DIR) && terraform plan

.PHONY: tf-apply
tf-apply:
	cd $(TF_DIR) && terraform apply

.PHONY: tf-apply-all
tf-apply-all:
	cd $(TF_DIR) && terraform init && terraform fmt && terraform validate && terraform plan && terraform apply

.PHONY: tf-destroy
tf-destroy:
	cd $(TF_DIR) && terraform destroy

.PHONY: k3d-create-dev
k3d-create-dev:
	@if k3d cluster list | grep -q "^dev "; then \
		echo "$(YELLOW)[SKIP] dev cluster ja existe.$(RESET)"; \
	else \
		k3d cluster create dev \
			--servers 1 \
			--agents 1 \
			--api-port 0.0.0.0:$(DEV_API_PORT) \
			--port $(DEV_PORT):$(NGINX_PORT)@loadbalancer \
			--registry-use k3d-$(REGISTRY_NAME):$(REGISTRY_PORT) \
			--wait; \
	fi

.PHONY: k3d-create-prod
k3d-create-prod:
	@if k3d cluster list | grep -q "^prod "; then \
		echo "$(YELLOW)[SKIP] prod cluster ja existe.$(RESET)"; \
	else \
		k3d cluster create prod \
			--servers 1 \
			--agents 1 \
			--api-port 0.0.0.0:$(PROD_API_PORT) \
			--port $(PROD_PORT):$(NGINX_PORT)@loadbalancer \
			--registry-use k3d-$(REGISTRY_NAME):$(REGISTRY_PORT) \
			--wait; \
	fi

.PHONY: k3d-create-registry
k3d-create-registry:
	@if ! k3d registry list | grep -q "$(REGISTRY_HOST)"; then \
	  k3d registry create $(REGISTRY_NAME) --port $(REGISTRY_PORT); \
	else \
		echo "$(YELLOW)[SKIP] registro $(REGISTRY_NAME) ja existe.$(RESET)"; \
	fi

.PHONY: k3d-create
k3d-create: k3d-create-registry k3d-create-dev k3d-create-prod

.PHONY: k3d-delete-dev
k3d-delete-dev:
	@if k3d cluster list | grep -q "^dev "; then \
		k3d cluster delete dev; \
	else \
		echo "$(YELLOW)[SKIP] dev cluster nao existe.$(RESET)"; \
	fi

.PHONY: k3d-delete-prod
k3d-delete-prod:
	@if k3d cluster list | grep -q "^prod "; then \
		k3d cluster delete prod; \
	else \
		echo "$(YELLOW)[SKIP] prod cluster nao existe.$(RESET)"; \
	fi

.PHONY: k3d-delete-registry
k3d-delete-registry:
	@if k3d registry list | grep -q "$(REGISTRY_HOST)"; then \
	  k3d registry delete $(REGISTRY_NAME); \
	else \
	  echo "$(YELLOW)[SKIP] registry nao existe.$(RESET)"; \
	fi

.PHONY: k3d-delete
k3d-delete: k3d-delete-registry k3d-delete-dev k3d-delete-prod

.PHONY: k3d-import-dev
k3d-import-dev:
	k3d image import $(FRONTEND_IMAGE):$(IMAGE_TAG) $(BACKEND_IMAGE):$(IMAGE_TAG) -c dev

.PHONY: k3d-import-prod
k3d-import-prod:
	k3d image import $(FRONTEND_IMAGE):$(IMAGE_TAG) $(BACKEND_IMAGE):$(IMAGE_TAG) -c prod

.PHONY: k3d-import
k3d-import: k3d-import-dev k3d-import-prod

.PHONY: docker-push-registry
docker-push-registry:
	docker tag $(FRONTEND_IMAGE):$(IMAGE_TAG) $(REGISTRY_PREFIX)/$(FRONTEND_IMAGE):$(IMAGE_TAG)
	docker tag $(BACKEND_IMAGE):$(IMAGE_TAG)  $(REGISTRY_PREFIX)/$(BACKEND_IMAGE):$(IMAGE_TAG)
	docker push $(REGISTRY_PREFIX)/$(FRONTEND_IMAGE):$(IMAGE_TAG)
	docker push $(REGISTRY_PREFIX)/$(BACKEND_IMAGE):$(IMAGE_TAG)

.PHONY: helm-dev-import
helm-dev-import:
	kubectl config use-context $(DEV_CONTEXT)
	kubectl create namespace $(K8S_NAMESPACE) --dry-run=client -o yaml | kubectl apply -f -
	helm upgrade --install backend ./helm/backend \
	  --namespace $(K8S_NAMESPACE) \
	  --set image.repository=$(BACKEND_IMAGE) \
	  --set image.tag=$(IMAGE_TAG) \
	  --set ingress.host=dev.backend.local
	helm upgrade --install frontend ./helm/frontend \
	  --namespace $(K8S_NAMESPACE) \
	  --set image.repository=$(FRONTEND_IMAGE) \
	  --set image.tag=$(IMAGE_TAG) \
	  --set ingress.host=dev.frontend.local

.PHONY: helm-prod-import
helm-prod-import:
	kubectl config use-context $(PROD_CONTEXT)
	kubectl create namespace $(K8S_NAMESPACE) --dry-run=client -o yaml | kubectl apply -f -
	helm upgrade --install backend ./helm/backend \
	  --namespace $(K8S_NAMESPACE) \
	  --set image.repository=$(BACKEND_IMAGE) \
	  --set image.tag=$(IMAGE_TAG) \
	  --set ingress.host=prod.backend.local
	helm upgrade --install frontend ./helm/frontend \
	  --namespace $(K8S_NAMESPACE) \
	  --set image.repository=$(FRONTEND_IMAGE) \
	  --set image.tag=$(IMAGE_TAG) \
	  --set ingress.host=prod.frontend.local

.PHONY: helm-import
helm-import: helm-dev-import helm-prod-import

.PHONY: helm-dev-registry
helm-dev-registry:
	kubectl config use-context $(DEV_CONTEXT)
	kubectl create namespace $(K8S_NAMESPACE) --dry-run=client -o yaml | kubectl apply -f -
	helm upgrade --install backend ./helm/backend \
	  --namespace $(K8S_NAMESPACE) \
	  --set image.repository=$(REGISTRY_PREFIX)/$(BACKEND_IMAGE) \
	  --set image.tag=$(IMAGE_TAG) \
	  --set ingress.host=dev.backend.local
	helm upgrade --install frontend ./helm/frontend \
	  --namespace $(K8S_NAMESPACE) \
	  --set image.repository=$(REGISTRY_PREFIX)/$(FRONTEND_IMAGE) \
	  --set image.tag=$(IMAGE_TAG) \
	  --set ingress.host=dev.frontend.local

.PHONY: helm-prod-registry
helm-prod-registry:
	kubectl config use-context $(PROD_CONTEXT)
	kubectl create namespace $(K8S_NAMESPACE) --dry-run=client -o yaml | kubectl apply -f -
	helm upgrade --install backend ./helm/backend \
	  --namespace $(K8S_NAMESPACE) \
	  --set image.repository=$(REGISTRY_PREFIX)/$(BACKEND_IMAGE) \
	  --set image.tag=$(IMAGE_TAG) \
	  --set ingress.host=prod.backend.local
	helm upgrade --install frontend ./helm/frontend \
	  --namespace $(K8S_NAMESPACE) \
	  --set image.repository=$(REGISTRY_PREFIX)/$(FRONTEND_IMAGE) \
	  --set image.tag=$(IMAGE_TAG) \
	  --set ingress.host=prod.frontend.local

.PHONY: helm-registry
helm-registry: helm-dev-registry helm-prod-registry

.PHONY: kubectl-dev-pods
kubectl-dev-pods:
	kubectl --context $(DEV_CONTEXT) -n $(K8S_NAMESPACE) get pods

.PHONY: kubectl-prod-pods
kubectl-prod-pods:
	kubectl --context $(PROD_CONTEXT) -n $(K8S_NAMESPACE) get pods

.PHONY: kubectl-pods
kubectl-pods: kubectl-dev-pods kubectl-prod-pods

.PHONY: kubectl-show-config
kubectl-show-config:
	kubectl config get-contexts