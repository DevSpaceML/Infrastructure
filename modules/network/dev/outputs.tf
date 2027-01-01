output "subnet_id_list" {
  value = { for k,s in aws_subnet.this : k => s.id }
}

output "secgroup_id_list" {
  value = { for sgn,sg in aws_security_group.this : sgn => sg.id }
}

output "vpc_id" {
  value = aws_vpc.this.id
}

output "security_groups" {
  value = aws_security_group.this
}