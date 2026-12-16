# Lab nodes accept nothing from outside the group. Inside it, all traffic is allowed:
# API server 6443, etcd 2379-2380, kubelet 10250, NodePorts, and CNI overlays
# (Calico IP-in-IP is protocol 4, VXLAN is UDP 4789), so any CNI works.
resource "aws_security_group" "lab" {
  name        = "${var.name_prefix}-lab-nodes"
  description = "CKA lab nodes: no inbound from outside the group, SSM only"
  vpc_id      = data.aws_vpc.main.id
  tags = {
    Name = "${var.name_prefix}-lab-nodes"
  }
}

resource "aws_vpc_security_group_ingress_rule" "intra_cluster" {
  security_group_id            = aws_security_group.lab.id
  description                  = "All traffic between lab nodes"
  referenced_security_group_id = aws_security_group.lab.id
  ip_protocol                  = "-1"
}

resource "aws_vpc_security_group_egress_rule" "all" {
  security_group_id = aws_security_group.lab.id
  description       = "Egress via NAT: apt, pkgs.k8s.io, container registries, SSM"
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}
