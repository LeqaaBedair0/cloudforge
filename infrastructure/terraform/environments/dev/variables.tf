variable "project_name" {
  type    = string
  default = "cloudforge"
}

variable "environment" {
  type    = string
  default = "dev"
}

variable "registry" {
  type    = string
  default = "ghcr.io/leqaabedair0"
}

variable "image_tag" {
  type    = string
  default = "sha-dfa09abb2fe24151e7a013fe323ea54f7b14e878"
}

variable "database_name" {
  type    = string
  default = "authdb"
}

variable "database_user" {
  type    = string
  default = "cloudforge"
}

variable "database_password" {
  type      = string
  sensitive = true
}

variable "root_password" {
  type      = string
  sensitive = true
}

variable "jwt_secret" {
  type      = string
  sensitive = true
}

variable "auth_port" {
  type    = number
  default = 8000
}

variable "task_port" {
  type    = number
  default = 3000
}
