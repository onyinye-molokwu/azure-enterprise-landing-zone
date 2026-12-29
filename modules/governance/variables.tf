variable "resource_group_ids" {
  description = "Landing zone resource group IDs"
  type        = map(string)
}

variable "location" {
  type = string
}

variable "hub_resource_group_name" {
  type = string
}

variable "tags" {
  type = map(string)
}
