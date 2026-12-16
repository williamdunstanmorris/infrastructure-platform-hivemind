# cka-lab

A throwaway kubeadm practice cluster for the CKA: 1 control plane + 2 workers (Ubuntu 24.04).
It is its own Terraform root with its own state and VPC, so creating or destroying it cannot
affect `infrastructure/`. The nodes have public IPs for outbound traffic only (cheaper than a NAT
gateway); the security group allows nothing in, and shell access is through SSM Session Manager.

Nodes come up **prepared but not clustered**: swap off, kernel modules and sysctls set, containerd
(systemd cgroups), `kubeadm`/`kubelet`/`kubectl` held at `kubernetes_minor_version`, and `etcdctl`.
Running `kubeadm init` and `join` is the first exercise. Set `preinstall_packages = false` to
practise the install from bare Ubuntu instead.

## Usage

From `cka-lab/`:

```sh
terraform init                                 # first time only
terraform apply                                # create the lab
terraform output nodes                         # instance ids + connect commands
aws ssm start-session --target <id> --profile hm-william
sudo -i
test -f /var/lib/cka-lab-ready && echo ready   # node prep finished?

terraform destroy                              # removes the lab and nothing else
```

Cost: roughly $0.12/hour for the default sizes (t3.medium + 2x t3.small in eu-central-1, their
disks and three public IPv4 addresses). Destroy it after every session.

## Exercises (mapped to the CKA syllabus)

1. **Build the cluster.** `kubeadm init --pod-network-cidr=192.168.0.0/16` on `cka-cp-1`,
   install Calico (its default pool doesn't overlap the VPC's 10.0.0.0/24), join both workers.
2. **etcd backup and restore.** `etcdctl snapshot save` using the certs in
   `/etc/kubernetes/pki/etcd`, delete a Deployment, restore, and repoint the etcd static pod.
3. **Upgrade the cluster** one minor version: control plane first, then drain, upgrade and
   uncordon each worker. You need to change the repo in `/etc/apt/sources.list.d/kubernetes.list`.
4. **Troubleshoot.** Break things on purpose and fix them: stop the kubelet, corrupt
   `/etc/kubernetes/manifests/kube-apiserver.yaml`, give a node a wrong containerd config.
5. **NetworkPolicy.** Default-deny a namespace, then allow only specific traffic (Calico enforces it).
6. **Storage.** hostPath / local PersistentVolumes, PersistentVolumeClaims, StorageClasses.
7. **Scheduling.** Taints and tolerations, node affinity, resource requests and limits, static pods.
8. **RBAC.** Create a user with a certificate signed by the cluster CA, then Roles and RoleBindings.

Exam versions move: set `kubernetes_minor_version` to one minor below the current CKA version
so exercise 3 upgrades you onto the exam version.
