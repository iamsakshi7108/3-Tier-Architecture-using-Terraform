# print app-server-ip
output "public_ip" {
    value = aws_instance.public_server.public_ip
}

# print db-server private_ip
output "private_ip1" {
    value = aws_instance.private_server1.private_ip 
}
# print db-server private_ip
output "private_ip2" {
    value = aws_instance.private_server2.private_ip 
}