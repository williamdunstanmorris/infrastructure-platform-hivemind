locals {
  nodes = merge(
    { "${var.name_prefix}-cp-1" = { role = "control-plane", type = var.control_plane_instance_type } },
    { for i in range(var.worker_count) :
      "${var.name_prefix}-worker-${i + 1}" => { role = "worker", type = var.worker_instance_type }
    }
  )
}

resource "aws_instance" "node" {
  for_each = local.nodes

  ami                         = data.aws_ssm_parameter.ubuntu.value
  instance_type               = each.value.type
  subnet_id                   = aws_subnet.lab.id
  vpc_security_group_ids      = [aws_security_group.lab.id]
  iam_instance_profile        = aws_iam_instance_profile.node.name
  associate_public_ip_address = true
  # Lets pod traffic routed without an overlay pass through the instance.
  source_dest_check = false

  user_data = templatefile("${path.module}/templates/node-prep.sh.tftpl", {
    hostname            = each.key
    k8s_minor           = var.kubernetes_minor_version
    preinstall_packages = var.preinstall_packages
  })
  user_data_replace_on_change = true

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  root_block_device {
    volume_type = "gp3"
    volume_size = 20
    encrypted   = true
  }

  lifecycle {
    ignore_changes = [ami]
  }

  # user_data downloads packages on first boot, so the route out must exist before the node does.
  depends_on = [
    aws_route_table_association.lab,
    aws_vpc_security_group_egress_rule.all,
  ]

  tags = {
    Name = each.key
    Role = each.value.role
    Lab  = "cka"
  }
}
