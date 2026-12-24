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

# AJOUT
variable "cluster_name" {
  type = string
}

variable "client_security_group_id" {
  type        = string
  description = "Security group du cluster EKS, seul autorisé à joindre les bases."
}

variable "db_instance_class" {
  type    = string
  default = "db.t4g.micro"
}
