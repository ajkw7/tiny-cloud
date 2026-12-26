variable "name" {
  description = "Prefix for the names of all resources."
  type        = string
  default     = "tiny-cloud"

  validation {
    condition     = can(regex("^[a-z][a-z0-9]*(-[a-z0-9]+)*$", var.name)) && length(var.name) <= 40
    error_message = "Use at most 40 lowercase letters, digits and single hyphens, starting with a letter."
  }
}

variable "region" {
  description = "AWS region."
  type        = string
  default     = "us-east-1" # When it goes down, at least everyone else is down too.
}

variable "vpc_cidr" {
  description = "Address range of the VPC. Subnets take /24-sized slices of a /16."
  type        = string
  default     = "10.42.0.0/16"

  validation {
    condition     = can(cidrnetmask(var.vpc_cidr)) && endswith(var.vpc_cidr, "/16")
    error_message = "Must be an IPv4 /16, for example 10.42.0.0/16."
  }
}
