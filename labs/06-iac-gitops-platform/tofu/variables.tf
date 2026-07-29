variable "kubeconfig_path" {
  description = "Path to the kubeconfig file"
  type        = string
  default     = "~/.kube/config"
}

variable "kube_context" {
  description = "Kubernetes context managed by this lab"
  type        = string
  default     = "kind-cloud-native-lab"
}

variable "namespace" {
  description = "Namespace managed by OpenTofu"
  type        = string
  default     = "tofu-lab"
}
