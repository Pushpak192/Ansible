output "vpc_id" {
  description = "vpc_id"
  value       = aws_vpc.hope.id
}

output "Public_subnet_1_id" {
  description = "public subnet id 1"
  value       = aws_subnet.public_1
}

output "Public_subnet_2_id" {
  description = "public subnet id 2"
  value       = aws_subnet.public_2
}
output "Private_subnet_1_id" {
  description = "Private subnet 1 id"
  value       = aws_subnet.private_1

}
output "Private_subnet_2_id" {
  description = "Private subnet 2 id"
  value       = aws_subnet.private_2

}