variable "db_name" {
  description = "PostgreSQL database name"
  type        = string
  default     = "caveodb"
}

variable "db_user" {
  description = "PostgreSQL username"
  type        = string
  default     = "caveo"
}

variable "db_password" {
  description = "PostgreSQL password"
  type        = string
  sensitive   = true
  default     = "userEmulator1234"
}

variable "db_port" {
  description = "Host port exposed for PostgreSQL"
  type        = number
  default     = 5432
}

variable "db_host" {
  description = "Database host to be used by apps in Kubernetes (adjust for your setup)"
  type        = string
  default     = "localhost"
}

variable "k3d_binary" {
  description = "Path to the k3d binary"
  type        = string
  default     = "k3d"
}

variable "dev_cluster_name" {
  description = "k3d cluster name for DEV"
  type        = string
  default     = "dev"
}

variable "prod_cluster_name" {
  description = "k3d cluster name for PROD"
  type        = string
  default     = "prod"
}

variable "dev_ingress_port" {
  description = "Host port mapped to dev cluster ingress (traefik) port 80"
  type        = number
  default     = 8081
}

variable "prod_ingress_port" {
  description = "Host port mapped to prod cluster ingress (traefik) port 80"
  type        = number
  default     = 8082
}

variable "kubeconfig_path" {
  description = "Path to kubeconfig file"
  type        = string
  default     = "~/.kube/config"
}

variable "kubeconfig_dev_context" {
  description = "Kubeconfig context name for DEV cluster (k3d adds 'k3d-' prefix)"
  type        = string
  default     = "k3d-dev"
}

variable "kubeconfig_prod_context" {
  description = "Kubeconfig context name for PROD cluster"
  type        = string
  default     = "k3d-prod"
}