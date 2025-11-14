terraform {
  required_version = ">= 1.5.0"

  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.30"
    }
    null = {
      source  = "hashicorp/null"
      version = "~> 3.2"
    }
  }
}

provider "docker" {
  host = "unix://${pathexpand("~/.docker/run/docker.sock")}"
}

provider "kubernetes" {
  alias = "dev"

  config_path    = var.kubeconfig_path
  config_context = var.kubeconfig_dev_context
}

provider "kubernetes" {
  alias = "prod"

  config_path    = var.kubeconfig_path
  config_context = var.kubeconfig_prod_context
}

provider "null" {}
