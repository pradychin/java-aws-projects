output "devbox_public_ip" {
  value = aws_instance.devbox.public_ip
}

output "devbox_public_dns" {
  value = aws_instance.devbox.public_dns
}
