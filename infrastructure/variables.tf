variable "cka_lab_enabled" {
  type        = bool
  description = "Create the kubeadm CKA practice cluster (modules/aws-cka-lab). Leave false except while studying."
  default     = false
}
