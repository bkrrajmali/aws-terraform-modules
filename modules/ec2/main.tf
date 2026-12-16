resource "aws_instance" "this" {
  ami                         = var.ami
  instance_type               = var.instance_type
  key_name                    = var.key_name
  vpc_security_group_ids      = var.vpc_security_group_ids
  subnet_id                   = var.subnet_id
  associate_public_ip_address = var.associate_public_ip_address

  iam_instance_profile = var.iam_instance_profile
  user_data            = var.user_data

  dynamic "metadata_options" {
    for_each = var.metadata_hop_limit == null ? [] : [var.metadata_hop_limit]

    content {
      http_tokens                 = "required"
      http_put_response_hop_limit = metadata_options.value
    }
  }

  root_block_device {
    volume_type           = "gp3"
    volume_size           = var.volume_size
    encrypted             = true
    delete_on_termination = true
  }

  tags = merge(var.tags, { Name = var.name })

  # A newer AMI would replace the server and its disk. To move to one on purpose:
  # terraform apply -replace=<address of this instance>
  lifecycle {
    ignore_changes = [ami]
  }
}
