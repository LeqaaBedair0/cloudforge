output "container_name" {
  value = docker_container.mysql.name
}

output "database_host" {
  value = "mysql-db"
}

output "volume_name" {
  value = docker_volume.mysql_data.name
}
