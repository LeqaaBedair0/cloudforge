variable "container_name" {
  type = string
}

variable "image_name" {
  type    = string
  default = "nginx:alpine"
}

variable "network_name" {
  type = string
}

variable "external_port" {
  type = number
}
