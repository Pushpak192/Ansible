variable "vpc_cidr" {
  description = "cidr block range"
  type        = string
  default     = "10.0.0.0/16"

}

variable "public_subnet_1" {
  description = "cidr block for public subnet 1"
  type        = string
  default     = "10.0.1.0/24"

}

variable "public_subnet_2" {
  description = "cidr block for public subnet 2"
  type        = string
  default     = "10.0.11.0/24"

}

variable "private_subnet_1" {
  description = "cidr block for private subnet 1"
  type        = string
  default     = "10.0.2.0/24"

}

variable "private_subnet_2" {
  description = "cidr block for private subnet 2"
  type        = string
  default     = "10.0.12.0/24"

}