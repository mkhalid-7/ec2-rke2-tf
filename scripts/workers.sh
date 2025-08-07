#!/bin/bash


# ======== Configure RKE2 package for Workers (Agent) Nodes =======
export INSTALL_RKE2_TYPE=agent


mkdir -p /etc/rancher/rke2/


# ========== Create the RKE2 config file ========== 
cat << EOF > /etc/rancher/rke2/config.yaml
node-name: ${1}
server: https://${2}:9345
token: ${3}
cni: calico
EOF

# ======= RKE2 Version Specified in terraform.tfvars file ======== 
RKE2_VERSION=${4}   

# ========  Check if RKE2 is Installed, if not install it  ==================== 
if ! command -v rke2 > /dev/null; then
    echo "rke2 is not installed"
    curl -sfL https://get.rke2.io | INSTALL_RKE2_VERSION=${RKE2_VERSION} sh -
    systemctl enable rke2-agent.service
    systemctl start rke2-agent.service
    echo "rke2 installed and started successfully"
else
    # ==========  RKE2 is installed  ============== 
    INSTALLED_VERSION=$(rke2 --version | grep -oP 'rke2 version \K[^ ]+') 
    if [ "${INSTALLED_VERSION}" != "${RKE2_VERSION}" ]; then
        # ============   RKE2 is installed, but version is different, show an error and exit  =========
        echo "Error: Installed RKE2 version (${INSTALLED_VERSION}) does not match the specified version (${RKE2_VERSION})"
        exit 1
    else
        # ==============  RKE2 is installed and version that is installed and the version specifiend in terraform.tfvars file in matched. =============
        echo "Everything is up to date"
    fi
fi
