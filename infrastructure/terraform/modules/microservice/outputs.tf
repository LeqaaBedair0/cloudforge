output "container_id" {
  value = docker_container.service.id
}

output "container_name" {
  value = docker_container.service.name
}

output "image_id" {
  value = docker_image.service.image_id
}
