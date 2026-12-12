resource "docker_network" "cloudforge" {
  name   = "${var.project_name}-terraform-network"
  driver = var.network_driver
}

module "webserver" {
  source = "./modules/webserver"

  container_name = "${var.project_name}-${var.environment}-web"
  image_name     = "nginx:alpine"
  network_name   = docker_network.cloudforge.name
  external_port  = var.web_port
}

moved {
  from = docker_image.nginx
  to   = module.webserver.docker_image.nginx
}

moved {
  from = docker_container.web
  to   = module.webserver.docker_container.web
}
