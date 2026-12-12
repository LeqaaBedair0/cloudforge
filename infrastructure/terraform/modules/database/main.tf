terraform {
  required_providers {
    docker = {
      source = "kreuzwerker/docker"
    }
  }
}

resource "docker_image" "mysql" {
  name         = "mysql:8.4"
  keep_locally = true
}

resource "docker_volume" "mysql_data" {
  name = var.volume_name
}

resource "docker_container" "mysql" {
  name    = var.container_name
  image   = docker_image.mysql.image_id
  restart = "unless-stopped"

  env = [
    "MYSQL_DATABASE=${var.database_name}",
    "MYSQL_USER=${var.database_user}",
    "MYSQL_PASSWORD=${var.database_password}",
    "MYSQL_ROOT_PASSWORD=${var.root_password}"
  ]

  networks_advanced {
    name    = var.network_name
    aliases = ["mysql-db"]
  }

  volumes {
    volume_name    = docker_volume.mysql_data.name
    container_path = "/var/lib/mysql"
  }

  healthcheck {
    test = [
      "CMD-SHELL",
      "MYSQL_PWD=\"$MYSQL_PASSWORD\" mysql -h 127.0.0.1 -u \"$MYSQL_USER\" \"$MYSQL_DATABASE\" -e 'SELECT 1'"
    ]

    interval     = "10s"
    timeout      = "5s"
    retries      = 20
    start_period = "60s"
  }

  wait         = true
  wait_timeout = 300

  memory = 768
}
