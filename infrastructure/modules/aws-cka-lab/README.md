# aws-cka-lab

A throwaway kubeadm practice cluster for the CKA: 1 control plane + 2 workers (Ubuntu 24.04)
in the existing `Main` VPC's private subnets. No public IPs and no SSH: shell access is through
SSM Session Manager, like the bastion.

Nodes come up **prepared but not clustered**: swap off, kernel modules and sysctls set, containerd
(systemd cgroups), `kubeadm`/`kubelet`/`kubectl` held at `kubernetes_minor_version`, and `etcdctl`.
Running `kubeadm init` and `join` is the first exercise. Set `preinstall_packages = false` to
practise the install from bare Ubuntu instead.

## Usage

Off by default. From `infrastructure/`:

```sh
terraform apply -var cka_lab_enabled=true      # create (about 3 minutes)
terraform output cka_lab                       # instance ids + connect commands
aws ssm start-session --target <id> --profile hm-william
sudo -i
test -f /var/lib/cka-lab-ready && echo ready   # node prep finished?

terraform apply -var cka_lab_enabled=false     # destroy the lab when you're done
```

Cost: roughly $0.09/hour for the default sizes (t3.medium + 2x t3.small in eu-central-1),
plus the NAT gateway that already exists. Destroy it after every session.

## Exercises (mapped to the CKA syllabus)

1. **Build the cluster.** `kubeadm init --pod-network-cidr=192.168.0.0/16` on `cka-cp-1`,
   install Calico (its default pool doesn't overlap the VPC's 172.16.0.0/22), join both workers.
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
