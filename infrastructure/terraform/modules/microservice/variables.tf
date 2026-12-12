variable "container_name" {
  type = string
}

variable "image_name" {
  type = string
}

variable "network_name" {
  type = string
}

variable "internal_port" {
  type = number
}

variable "external_port" {
  type    = number
  default = null
}

variable "environment_variables" {
  type      = list(string)
  default   = []
  sensitive = true
}

variable "network_alias" {
  type = string
}
