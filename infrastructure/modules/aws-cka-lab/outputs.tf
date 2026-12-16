output "nodes" {
  description = "Lab nodes: instance id, private IP, and the command to open a shell"
  value = {
    for name, inst in aws_instance.node : name => {
      instance_id = inst.id
      private_ip  = inst.private_ip
      role        = local.nodes[name].role
      connect     = "aws ssm start-session --target ${inst.id} --profile hm-william"
    }
  }
}
