variable "name" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "data_subnet_ids" {
  type = list(string)
}

variable "multi_az" {
  type    = bool
  default = false
}

variable "services" {
  type        = list(string)
  description = "Une base logique et des identifiants par service."
}

variable "enable_redis" {
  type    = bool
  default = true
}
