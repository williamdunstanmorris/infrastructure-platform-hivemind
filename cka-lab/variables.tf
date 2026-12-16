variable "name_prefix" {
  type        = string
  description = "Prefix for every lab resource name and hostname"
  default     = "cka"
}

variable "vpc_cidr" {
  type        = string
  description = "CIDR for the lab VPC and its single subnet. Must not overlap the pod CIDR (192.168.0.0/16 in the exercises) or the kubeadm service CIDR (10.96.0.0/12)."
  default     = "10.0.0.0/24"
}

variable "kubernetes_minor_version" {
  type        = string
  description = "Kubernetes minor version to preinstall, e.g. \"1.36\". Pick one minor below the current CKA exam version so you can practise kubeadm upgrades."
  default     = "1.36"

  validation {
    condition     = can(regex("^1\\.[0-9]+$", var.kubernetes_minor_version))
    error_message = "Use a minor version like \"1.36\" (no patch number)."
  }
}

variable "worker_count" {
  type        = number
  description = "Number of worker nodes"
  default     = 2
}

variable "control_plane_instance_type" {
  type        = string
  description = "kubeadm preflight needs at least 2 vCPU and 2 GiB on the control plane"
  default     = "t3.medium"
}

variable "worker_instance_type" {
  type    = string
  default = "t3.small"
}

variable "preinstall_packages" {
  type        = bool
  description = "true: nodes come up with containerd, kubeadm, kubelet, kubectl and etcdctl installed (cluster not yet initialised). false: bare Ubuntu, to practise the full install by hand."
  default     = true
}
