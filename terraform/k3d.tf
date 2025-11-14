resource "null_resource" "k3d_registry" {
  triggers = {
    name       = "caveo-registry.localhost"
    k3d_binary = var.k3d_binary
  }

  provisioner "local-exec" {
    command = <<-EOT
        if ! ${self.triggers.k3d_binary} registry list | grep -q "${self.triggers.name}"; then
            ${self.triggers.k3d_binary} registry create ${self.triggers.name} --port 5001
        fi
        EOT
  }

  provisioner "local-exec" {
    when    = destroy
    command = "${self.triggers.k3d_binary} registry delete ${self.triggers.name} || true"
  }
}


resource "null_resource" "k3d_dev_cluster" {
  triggers = {
    cluster_name = var.dev_cluster_name
    ingress_port = tostring(var.dev_ingress_port)
    k3d_binary   = var.k3d_binary
  }

  depends_on = [null_resource.k3d_registry]

  provisioner "local-exec" {
    command = <<-EOT
        if ${self.triggers.k3d_binary} cluster list | grep -q "^${self.triggers.cluster_name} "; then
            echo "${self.triggers.cluster_name} cluster already exists, skipping creation."
            exit 0
        fi

        ${self.triggers.k3d_binary} cluster create ${self.triggers.cluster_name} \
            --servers 1 \
            --agents 1 \
            --port "${self.triggers.ingress_port}:80@loadbalancer" \
            --registry-use caveo-registry.localhost:5001 \
            --wait
        EOT
  }

  provisioner "local-exec" {
    when    = destroy
    command = "${self.triggers.k3d_binary} cluster delete ${self.triggers.cluster_name} || true"
  }
}


resource "null_resource" "k3d_prod_cluster" {
  triggers = {
    cluster_name = var.prod_cluster_name
    ingress_port = tostring(var.prod_ingress_port)
    k3d_binary   = var.k3d_binary
  }

  depends_on = [null_resource.k3d_registry]

  provisioner "local-exec" {
    command = <<-EOT
            if ${self.triggers.k3d_binary} cluster list | grep -q "^${self.triggers.cluster_name} "; then
                echo "${self.triggers.cluster_name} cluster already exists, skipping creation."
                exit 0
            fi
            
            ${self.triggers.k3d_binary} cluster create ${self.triggers.cluster_name} \
                --servers 1 \
                --agents 1 \
                --port "${self.triggers.ingress_port}:80@loadbalancer" \
                --registry-use caveo-registry.localhost:5001 \
                --wait
        EOT
  }

  provisioner "local-exec" {
    when    = destroy
    command = "${self.triggers.k3d_binary} cluster delete ${self.triggers.cluster_name} || true"
  }
}

