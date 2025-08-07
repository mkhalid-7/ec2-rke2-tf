#!/bin/bash

mkdir -p /etc/rancher/rke2/

# ========== Create the RKE2 config file ========== 

cat <<EOF >/etc/rancher/rke2/config.yaml
node-name: ${1}
cni: calico
tls-san:
  - ${2}

EOF

#   - ${3}
#   - ${4}

# ======= RKE2 Version Specified in terraform.tfvars file ======== 
RKE2_VERSION=${3}


# ========  Check if RKE2 is Installed, if not install it  ==================== 
if ! command -v rke2 > /dev/null; then
    echo "rke2 is not installed, I am installing it"
    curl -sfL https://get.rke2.io | INSTALL_RKE2_VERSION=${RKE2_VERSION} sh -
    systemctl enable rke2-server.service
    systemctl start rke2-server.service
    echo "RKE2 installed and started successfully"
else
    # ==========  RKE2 is installed  ============== 
    INSTALLED_VERSION=$(rke2 --version | grep -oP 'rke2 version \K[^ ]+') 
    if [ "${INSTALLED_VERSION}" != "${RKE2_VERSION}" ]; then
        # ============   RKE2 is installed, but version is different, show an error and exit  =========
        echo "Error: Currently Installed RKE2 version (${INSTALLED_VERSION}) does not match the specified version in terraform.tfvars file (${RKE2_VERSION})"
        exit 1
    else
        # ==============  RKE2 is installed and version that is installed and the version specifiend in terraform.tfvars file in matched. =============
        echo "Everything is up to date"
    fi
fi



# =========  Installing Kubectl ===========
sudo snap install kubectl --classic

# ====== Configuring Kubectl ============
mkdir -p /home/ubuntu/.kube
sudo cp /etc/rancher/rke2/rke2.yaml /home/ubuntu/.kube/config
sudo chmod 600 /home/ubuntu/.kube/config
sudo chown ubuntu:ubuntu /home/ubuntu/.kube/config

# install helm 
curl -fsSL -o get_helm.sh https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3
chmod 700 get_helm.sh
./get_helm.sh
helm version