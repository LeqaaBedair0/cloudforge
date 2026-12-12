variable "project_name" {
  description = "Name of the project"
  type        = string
  default     = "cloudforge"
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "dev"
}

variable "network_driver" {
  description = "Docker network driver"
  type        = string
  default     = "bridge"
}

variable "web_port" {
  description = "External web server port"
  type        = number
  default     = 8085
}
