variable "cluster_name" {
  type    = string
  default = "last_hope"

}

variable "private_subnet_ids" {
  type    = list(string)
  default = ["aws_private_subnet_1", "aws_pivate_subnet_2"]

}