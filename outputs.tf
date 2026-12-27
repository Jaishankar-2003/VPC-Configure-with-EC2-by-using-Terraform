output "vpc_id" {
  description = "ID of the created VPC"
  value       = aws_vpc.myvpc.id
}

output "vpc_cidr" {
  description = "CIDR block of the VPC"
  value       = aws_vpc.myvpc.cidr_block
}

output "vpc_name" {
  description = "Name of the VPC"
  value       = var.vpc_name
}

output "subnet_id" {
  description = "ID of the public subnet"
  value       = aws_subnet.mysubnet.id
}

output "subnet_cidr" {
  description = "CIDR block of the public subnet"
  value       = aws_subnet.mysubnet.cidr_block
}

output "subnet_availability_zone" {
  description = "Availability Zone of the subnet"
  value       = aws_subnet.mysubnet.availability_zone
}

output "internet_gateway_id" {
  description = "ID of the Internet Gateway"
  value       = aws_internet_gateway.myigw.id
}

output "route_table_id" {
  description = "Public route table ID"
  value       = aws_route_table.myrt.id
}

output "security_group_id" {
  description = "ID of the EC2 security group"
  value       = aws_security_group.mysg.id
}