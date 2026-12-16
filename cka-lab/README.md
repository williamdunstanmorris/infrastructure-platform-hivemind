# cka-lab

A throwaway kubeadm practice cluster for the CKA: 1 control plane + 2 workers (Ubuntu 24.04).
It is its own Terraform root with its own state and VPC, so creating or destroying it cannot
affect `infrastructure/`. The nodes have public IPs for outbound traffic only (cheaper than a NAT
gateway); the security group allows nothing in, and shell access is through SSM Session Manager.

Nodes come up **prepared but not clustered**: swap off, kernel modules and sysctls set, containerd
(systemd cgroups), `kubeadm`/`kubelet`/`kubectl` held at `kubernetes_minor_version`, and `etcdctl`.
Turning them into a cluster is the first exercise. Set `preinstall_packages = false` to practise
installing the packages yourself too (swap, kernel modules and sysctls are still done for you).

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

No commands here on purpose. Exam-style tasks, with a few hints, are in [EXERCISES.md](EXERCISES.md).

1. **Build the cluster.** Control plane on `cka-cp-1`, Calico as the CNI, both workers joined. The pod
   network must not overlap the VPC's `10.0.0.0/24`.
2. **etcd backup and restore.** Back up etcd, delete a Deployment, then get it back from the backup.
3. **Upgrade the cluster** by one minor version, one node at a time.
4. **Troubleshoot.** Break a node, a control plane component and an application, then repair each one.
5. **NetworkPolicy.** Isolate a namespace, then allow only specific traffic.
6. **Storage.** Static and dynamic provisioning, access modes and reclaim policies.
7. **Scheduling.** Control which nodes Pods can and cannot run on.
8. **RBAC.** Give a new user their own credentials and only the access they need.

Exam versions move: set `kubernetes_minor_version` to one minor below the current CKA version
so exercise 3 upgrades you onto the exam version.
