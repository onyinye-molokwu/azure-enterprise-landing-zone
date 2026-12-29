variable "subscription_id" {
  description = "Azure subscription ID"
  type        = string
}

variable "location" {
  description = "Azure deployment region"
  type        = string
  default     = "eastus"
}

variable "project_name" {
  description = "Landing zone project name"
  type        = string
  default     = "landing-zone"
}

variable "tags" {
  description = "Common resource tags"
  type        = map(string)

  default = {
    Project   = "Azure Enterprise Landing Zone"
    ManagedBy = "Terraform"
    Owner     = "Onyinye Molokwu"
    Purpose   = "Cloud Engineering Portfolio"
  }
}
