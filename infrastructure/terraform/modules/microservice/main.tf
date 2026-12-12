terraform {
  required_providers {
    docker = {
      source = "kreuzwerker/docker"
    }
  }
}

resource "docker_image" "service" {
  name         = var.image_name
  keep_locally = true
}

resource "docker_container" "service" {
  name    = var.container_name
  image   = docker_image.service.image_id
  restart = "unless-stopped"

  env = var.environment_variables

  networks_advanced {
    name    = var.network_name
    aliases = [var.network_alias]
  }

  dynamic "ports" {
    for_each = var.external_port == null ? [] : [var.external_port]

    content {
      internal = var.internal_port
      external = ports.value
      ip       = "127.0.0.1"
    }
  }
}
