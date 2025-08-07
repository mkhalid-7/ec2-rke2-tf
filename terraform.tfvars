#  ===========  AWS Region =======
region     = "us-east-1"
access_key = ""
secret_key = ""

# ======= EC2 Configs ============
master_name = "ranchermkhalid-master"
worker_name = "rancher-mkhalid-worker"
master_count = 1  # number of masters
worker_count = 1  # number of workers

instance_type    = "t3.medium" # 2 vCPU 4 GiB Memory
ami              = "ami-084568db4383264d4"
volume_size = 50
volume_type = "gp3"


# ========= iam profile ======
iam_role_name = ""
policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
iam_instance_profile = ""


key_name         = ""
public_key_path  = ""
private_key_path = ""

security_group_name = ""
subnet_id = "" 


ssh_user = "ubuntu"

rke2_version = "v1.31.11+rke2r1"
# rke2_version = "v1.33.1+rke2r1"
# rke2_version = "v1.26.10+rke2r1"
