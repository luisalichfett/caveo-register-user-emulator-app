resource "docker_network" "caveo_net" {
  name = "caveo_net"
}

resource "docker_image" "postgres" {
  name         = "postgres:13-alpine"
  keep_locally = true
}

resource "docker_container" "caveodb" {
  name  = "caveodb"
  image = docker_image.postgres.image_id

  networks_advanced {
    name = docker_network.caveo_net.name
  }

  env = [
    "POSTGRES_DB=${var.db_name}",
    "POSTGRES_USER=${var.db_user}",
    "POSTGRES_PASSWORD=${var.db_password}",
  ]

  ports {
    internal = 5432
    external = var.db_port
  }

  restart = "unless-stopped"
}
