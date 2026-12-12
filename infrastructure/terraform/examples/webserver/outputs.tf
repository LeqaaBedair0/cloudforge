output "network_name" {
  value = docker_network.cloudforge.name
}

output "network_id" {
  value = docker_network.cloudforge.id
}

output "container_name" {
  value = module.webserver.container_name
}

output "web_url" {
  value = module.webserver.web_url
}
