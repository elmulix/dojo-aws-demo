output "url" {
  value = "http://${aws_instance.dojo_web.public_ip}"
}

output "instance_id" {
  value = aws_instance.dojo_web.id
}

output "instance_type" {
  value = aws_instance.dojo_web.instance_type
}
