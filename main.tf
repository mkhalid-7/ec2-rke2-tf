# master nodes
module "ec2_masters" {
  source = "../../modules/ec2"
  count =   var.master_count

  instance_name =  "${var.master_name}-${count.index + 1}"
  ami = var.ami
  instance_type =  var.instance_type
  volume_size = var.volume_size
  volume_type = var.volume_type
  subnet_id = var.subnet_id
  iam_instance_profile = module.ec2_instance_profile.name
  key_name = module.key_pair.name
  security_group_name = module.security_group.name
  security_group_id = module.security_group.id  
}

# workker nodes
module "ec2_workers" {
  source = "../../modules/ec2"
  count =   var.worker_count

  instance_name =  "${var.worker_name}-${count.index + 1}"
  ami = var.ami
  instance_type =  var.instance_type
  volume_size = var.volume_size
  volume_type = var.volume_type
  subnet_id = var.subnet_id
  iam_instance_profile = module.ec2_instance_profile.name
  key_name = module.key_pair.name
  security_group_name = module.security_group.name
  security_group_id = module.security_group.id  
}




resource "null_resource" "deploying_master_1" {
  triggers = {
    always_run = timestamp()
  }
  depends_on = [module.ec2_masters]
  
  connection {
    host        = module.ec2_masters[0].public_ip
    type        = "ssh"
    user        = var.ssh_user
    private_key = file(var.private_key_path)
  }

  provisioner "file" {
    source      = "scripts/master_1.sh"
    destination = "/tmp/master_1.sh"
  }

  provisioner "remote-exec" {
    inline = [
      "set -e",
      "echo 'Waiting for cloud-init to complete...'",
      "until sudo cloud-init status --wait > /dev/null 2>&1; do sleep 1; done",
      "echo 'Completed cloud-init!'",
      "sudo bash /tmp/master_1.sh '${module.ec2_masters[0].name}' '${module.ec2_masters[0].private_ip}' '${var.rke2_version}'",
      "sleep 10",
      "exit",
    ]
    on_failure = fail
  }

}


data "external" "get_token" {

  program = ["bash", "-c", <<-EOF
    until token=$(ssh -o StrictHostKeyChecking=no -i ${var.private_key_path} ubuntu@${module.ec2_masters[0].public_ip} 'sudo cat /var/lib/rancher/rke2/server/node-token'); do sleep 1; done
    echo "{\"token\":\"$token\"}"
    EOF
  ]
  depends_on = [null_resource.deploying_master_1]
}




resource "null_resource" "remote_exec_worker" {
  triggers = {
    always_run = timestamp()
  }
  for_each = { for i in range(1, var.worker_count + 1) : i => {} }
  depends_on = [null_resource.deploying_master_1] 

  connection {
    host        = module.ec2_workers[each.key -1].public_ip
    type        = "ssh"
    user        = var.ssh_user
    private_key = file(var.private_key_path)
  }

  provisioner "file" {
    source      = "scripts/workers.sh"
    destination = "/tmp/workers.sh"
  }

  provisioner "remote-exec" {
    inline = [
      "echo 'Waiting for cloud-init to complete...'",
      "until sudo cloud-init status --wait > /dev/null 2>&1; do sleep 1; done",
      "echo 'Completed cloud-init!'",
      "sudo bash /tmp/workers.sh '${module.ec2_workers[each.key - 1].name}' '${module.ec2_masters[0].private_ip}' '${data.external.get_token.result.token}' '${var.rke2_version}'",      
      "sleep 10",
      "exit",
    ]
    on_failure = fail
  }
}





module "security_group" {
  source = "../../modules/security_group" // allow all trrafic
  security_group_name = var.security_group_name  
}

module "key_pair" {
  source = "../../modules/key_pair"
  key_name = var.key_name
  public_key_path = var.public_key_path
  
}

module "ec2_instance_profile" {
  source = "../../modules/iam_profile"
  iam_instance_profile = var.iam_instance_profile
  iam_role_name = var.iam_role_name
  policy_arn = var.policy_arn
}