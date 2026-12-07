# Example: Using extra_values to fully customize Helm chart values
module "devzero_cluster" {
  source = ".."

  cluster_name = "custom-cluster"

  # Deploy both components with extensive customization
  enable_zxporter = true
  enable_operator = true

  # Override any Helm value for zxporter
  zxporter_extra_values = [
    {
      name  = "nodeSelector.workload-type"
      value = "monitoring"
    },
    {
      name  = "tolerations[0].key"
      value = "monitoring"
    },
    {
      name  = "tolerations[0].operator"
      value = "Equal"
    },
    {
      name  = "tolerations[0].value"
      value = "dedicated"
    },
    {
      name  = "tolerations[0].effect"
      value = "NoSchedule"
    }
  ]

  # Override any Helm value for operator
  operator_extra_values = [
    {
      name  = "operator.resources.requests.cpu"
      value = "100m"
    },
    {
      name  = "operator.resources.requests.memory"
      value = "128Mi"
    }
  ]
}