output "auth_url" {
  value = "http://localhost:${var.auth_port}"
}

output "task_url" {
  value = "http://localhost:${var.task_port}"
}

output "network_name" {
  value = docker_network.cloudforge.name
}

output "database_volume" {
  value = module.database.volume_name
}

output "containers" {
  value = {
    auth     = module.auth.container_name
    task     = module.task.container_name
    notify   = module.notify.container_name
    database = module.database.container_name
  }
}
