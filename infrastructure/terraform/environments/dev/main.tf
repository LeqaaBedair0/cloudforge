locals {
  prefix = "${var.project_name}-tf-${var.environment}"
}

resource "docker_network" "cloudforge" {
  name   = "${local.prefix}-network"
  driver = "bridge"
}

module "database" {
  source = "../../modules/database"

  container_name    = "${local.prefix}-mysql"
  volume_name       = "${local.prefix}-mysql-data"
  network_name      = docker_network.cloudforge.name
  database_name     = var.database_name
  database_user     = var.database_user
  database_password = var.database_password
  root_password     = var.root_password
}

module "auth" {
  source = "../../modules/microservice"

  container_name = "${local.prefix}-auth"
  image_name     = "${var.registry}/cloudforge-auth-service:${var.image_tag}"
  network_name   = docker_network.cloudforge.name
  network_alias  = "auth-service"

  internal_port = 8000
  external_port = var.auth_port

  environment_variables = [
    "DB_HOST=${module.database.database_host}",
    "DB_NAME=${var.database_name}",
    "DB_USER=${var.database_user}",
    "DB_PASSWORD=${var.database_password}",
    "JWT_SECRET=${var.jwt_secret}",
    "GIN_MODE=release"
  ]

  depends_on = [module.database]
}

module "notify" {
  source = "../../modules/microservice"

  container_name = "${local.prefix}-notify"
  image_name     = "${var.registry}/cloudforge-notify-service:${var.image_tag}"
  network_name   = docker_network.cloudforge.name
  network_alias  = "notify-service"

  internal_port = 8080
}

module "task" {
  source = "../../modules/microservice"

  container_name = "${local.prefix}-task"
  image_name     = "${var.registry}/cloudforge-task-service:${var.image_tag}"
  network_name   = docker_network.cloudforge.name
  network_alias  = "task-service"

  internal_port = 3000
  external_port = var.task_port

  environment_variables = [
    "JWT_SECRET=${var.jwt_secret}",
    "NOTIFY_URL=http://notify-service:8080"
  ]

  depends_on = [module.auth, module.notify]
}
