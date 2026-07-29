resource "kubernetes_namespace_v1" "lab" {
  metadata {
    name = var.namespace
    labels = {
      "app.kubernetes.io/managed-by" = "opentofu"
      "environment"                  = "lab"
    }
  }
}

resource "kubernetes_resource_quota_v1" "lab" {
  metadata {
    name      = "compute-budget"
    namespace = kubernetes_namespace_v1.lab.metadata[0].name
  }
  spec {
    hard = {
      "requests.cpu"    = "1"
      "requests.memory" = "1Gi"
      "limits.cpu"      = "2"
      "limits.memory"   = "2Gi"
      "pods"            = "10"
    }
  }
}
