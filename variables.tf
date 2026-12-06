variable "region" {
  description = "AWS region"
  type        = string
  default     = "ap-southeast-1" # Singapore
}

variable "az" {
  description = "Availability Zone"
  type        = string
  default     = "ap-southeast-1a"
}

variable "my_ip" {
  description = "IP public cua ban dang CIDR, vi du 1.2.3.4/32"
  type        = string
}

variable "key_name" {
  description = "Ten Key Pair da tao tren AWS"
  type        = string
}

variable "instance_type" {
  type    = string
  default = "t3.micro"
}
