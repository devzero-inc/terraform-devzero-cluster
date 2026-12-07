variable "cluster_name" {
  type        = string
  description = "The name of the cluster"
}

variable "team_id" {
  type        = string
  description = "ID of the DevZero team the cluster is registered in, such as a devzero_team's id. Unset, the cluster registers in the provider's team_id. It is fixed once the cluster is registered: a change is refused at plan, so the module never moves or re-creates a cluster."
  default     = null
}

variable "endpoint" {
  type        = string
  description = "The endpoint of the control plane"
  default     = "https://dakr.devzero.io"
}

variable "enable_zxporter" {
  type        = bool
  description = "Whether to install the zxporter component"
  default     = true
}

variable "enable_operator" {
  type        = bool
  description = "Whether to install the devzero-operator component"
  default     = true
}

variable "cloud_provider" {
  type        = string
  description = "The cloud provider of the cluster. Supported values: aws, azure, gcp, oci, other, \"\". \"\" installs zxporter as other. For the operator chart 0.5.x only azure changes anything; charts before 0.5.0 run without cloud credentials for \"\", oci and other."
  default     = ""

  validation {
    condition     = contains(["aws", "azure", "gcp", "oci", "other", ""], var.cloud_provider)
    error_message = "cloud_provider must be one of: aws, azure, gcp, oci, other, or empty string (\"\")."
  }
}

variable "provision_prometheus" {
  type        = bool
  description = "Whether to provision prometheus. Only zxporter charts before 0.0.99 read it."
  default     = true
}

variable "enable_scheduler" {
  type        = bool
  description = "Whether to enable the scheduler. No chart version reads it; the DevZero scheduler is `operator.customScheduler`, set through `operator_extra_values`."
  default     = true
}

variable "enable_live_migration_agent" {
  type        = bool
  description = "Whether to enable the live migration agent"
  default     = false
}

variable "runtime" {
  type        = string
  description = "The runtime of the cluster. Supported values: containerd, rke2, k3s."
  default     = "containerd"

  validation {
    condition     = contains(["containerd", "rke2", "k3s"], var.runtime)
    error_message = "runtime must be one of: containerd, rke2, k3s."
  }
}

variable "containerd_config_path" {
  type        = string
  description = "The path to the containerd config"
  default     = null
}

variable "containerd_socket_path" {
  type        = string
  description = "The path to the containerd socket"
  default     = null
}

variable "zxporter_extra_values" {
  type = list(object({
    name  = string
    value = string
  }))
  description = "Additional Helm values for the zxporter chart (as name->value)."
  default     = []
}

variable "operator_extra_values" {
  type = list(object({
    name  = string
    value = string
  }))
  description = "Additional Helm values for the devzero-operator chart (as name->value)."
  default     = []
}

variable "zxporter_chart_version" {
  type        = string
  description = "The Helm chart version for zxporter. A pin before 0.0.99 names the MPA Service differently (zxporter-mpa, not devzero-zxporter-controller-manager-mpa), so set operator.zxporterAddr through operator_extra_values."
  default     = "0.3.3"
}

variable "operator_chart_version" {
  type        = string
  description = "The Helm chart version for devzero-operator"
  default     = "0.5.5"
}

variable "namespace" {
  type        = string
  description = "Namespace for zxporter and devzero-operator."
  default     = "devzero-system"
}

variable "create_namespace" {
  type        = bool
  description = "Whether this module creates the namespace. Set false when the caller manages it."
  default     = true
}
