locals {
  containerd_config_path = {
    containerd = "/etc/containerd/config.toml"
    rke2       = "/var/lib/rancher/rke2/agent/etc/containerd/config.toml"
    k3s        = "/var/lib/rancher/k3s/agent/etc/containerd/config.toml"
  }
  operator_zxporter_addr = var.enable_zxporter ? [
    {
      name  = "operator.zxporterAddr"
      value = "devzero-zxporter-controller-manager-mpa.${var.namespace}.svc.cluster.local:50051"
    }
  ] : []
  containerd_socket_path = {
    containerd = "/run/containerd/containerd.sock"
    rke2       = "/run/k3s/containerd/containerd.sock"
    k3s        = "/run/k3s/containerd/containerd.sock"
  }
}

resource "devzero_cluster" "cluster" {
  name    = var.cluster_name
  team_id = var.team_id
}

resource "kubernetes_namespace_v1" "this" {
  count = var.create_namespace ? 1 : 0

  metadata {
    name = var.namespace
  }
}

resource "helm_release" "zxporter" {
  count = var.enable_zxporter ? 1 : 0

  name             = "zxporter"
  chart            = "zxporter"
  repository       = "oci://registry-1.docker.io/devzeroinc"
  namespace        = var.namespace
  create_namespace = false
  atomic           = true
  wait             = true
  version          = var.zxporter_chart_version

  set = concat([
    {
      name  = "zxporter.kubeContextName"
      value = var.cluster_name
    },
    {
      name  = "zxporter.k8sProvider"
      value = var.cloud_provider == "" ? "other" : var.cloud_provider
    },
    {
      name  = "global.k8sProvider"
      value = var.cloud_provider == "" ? "other" : var.cloud_provider
    },
    {
      name  = "monitoring.prometheus.enabled"
      value = tostring(var.provision_prometheus)
    },
    {
      name  = "zxporter.dakrUrl"
      value = var.endpoint
    }
  ], var.zxporter_extra_values)

  set_sensitive = [
    {
      name  = "zxporter.clusterToken"
      value = devzero_cluster.cluster.token
    }
  ]

  depends_on = [devzero_cluster.cluster, kubernetes_namespace_v1.this]
}

resource "helm_release" "devzero_operator" {
  count = var.enable_operator ? 1 : 0

  name             = "devzero-operator"
  chart            = "dakr-operator"
  repository       = "oci://registry-1.docker.io/devzeroinc"
  namespace        = var.namespace
  create_namespace = false
  atomic           = true
  wait             = true
  version          = var.operator_chart_version

  set = concat([
    {
      name  = "cloud"
      value = contains(["aws", "azure", "gcp"], var.cloud_provider) ? var.cloud_provider : ""
    },
    {
      name  = "operator.clusterName"
      value = var.cluster_name
    },
    {
      name  = "operator.noCloudCreds"
      value = tostring(!contains(["aws", "azure", "gcp"], var.cloud_provider))
    },
    {
      name  = "operator.endpoint"
      value = var.endpoint
    },
    {
      name  = "scheduler.enabled"
      value = tostring(var.enable_scheduler)
    },
    {
      name  = "scheduler.controlPlaneAddress"
      value = var.endpoint
    },
    {
      name  = "agent.enabled"
      value = tostring(var.enable_live_migration_agent)
    },
    {
      name  = "agent.runtime"
      value = var.runtime
    },
    {
      name  = "agent.containerdConfigPath"
      value = coalesce(var.containerd_config_path, lookup(local.containerd_config_path, var.runtime, "/etc/containerd/config.toml"))
    },
    {
      name  = "agent.containerdSock"
      value = coalesce(var.containerd_socket_path, lookup(local.containerd_socket_path, var.runtime, "/run/containerd/containerd.sock"))
    },
  ], local.operator_zxporter_addr, var.operator_extra_values)

  set_sensitive = [
    {
      name  = "operator.clusterToken"
      value = devzero_cluster.cluster.token
    },
    {
      name  = "scheduler.controlPlaneToken"
      value = devzero_cluster.cluster.token
    }
  ]

  depends_on = [devzero_cluster.cluster, kubernetes_namespace_v1.this]
}
