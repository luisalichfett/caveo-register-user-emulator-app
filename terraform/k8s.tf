resource "kubernetes_namespace" "dev_app" {
  provider   = kubernetes.dev
  depends_on = [null_resource.k3d_dev_cluster]

  metadata {
    name = "app"
  }
}

resource "kubernetes_namespace" "prod_app" {
  provider   = kubernetes.prod
  depends_on = [null_resource.k3d_prod_cluster]

  metadata {
    name = "app"
  }
}

resource "kubernetes_secret" "dev_caveodb" {
  provider   = kubernetes.dev
  depends_on = [null_resource.k3d_dev_cluster]

  metadata {
    name      = "caveodb-credentials"
    namespace = kubernetes_namespace.dev_app.metadata[0].name
  }

  data = {
    DB_HOST     = var.db_host
    DB_PORT     = tostring(var.db_port)
    DB_NAME     = var.db_name
    DB_USER     = var.db_user
    DB_PASSWORD = var.db_password
  }

  type = "Opaque"
}

resource "kubernetes_secret" "prod_caveodb" {
  provider   = kubernetes.prod
  depends_on = [null_resource.k3d_prod_cluster]

  metadata {
    name      = "caveodb-credentials"
    namespace = kubernetes_namespace.prod_app.metadata[0].name
  }

  data = {
    DB_HOST     = var.db_host
    DB_PORT     = tostring(var.db_port)
    DB_NAME     = var.db_name
    DB_USER     = var.db_user
    DB_PASSWORD = var.db_password
  }

  type = "Opaque"
}
