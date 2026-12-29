# Built-in Azure Policy definitions

data "azurerm_policy_definition" "allowed_locations" {
  display_name = "Allowed locations"
}

data "azurerm_policy_definition" "denied_resource_types" {
  display_name = "Not allowed resource types"
}

# Restrict deployment locations

resource "azurerm_resource_group_policy_assignment" "allowed_locations" {
  for_each = var.resource_group_ids

  name                 = "lz-allowed-locations"
  display_name         = "Landing Zone - Allowed Locations"
  resource_group_id    = each.value
  policy_definition_id = data.azurerm_policy_definition.allowed_locations.id

  parameters = jsonencode({
    listOfAllowedLocations = {
      value = [var.location]
    }
  })
}

# Prevent public IP creation

resource "azurerm_resource_group_policy_assignment" "deny_public_ip" {
  for_each = var.resource_group_ids

  name                 = "lz-deny-public-ip"
  display_name         = "Landing Zone - Deny Public IPs"
  resource_group_id    = each.value
  policy_definition_id = data.azurerm_policy_definition.denied_resource_types.id

  parameters = jsonencode({
    listOfResourceTypesNotAllowed = {
      value = ["Microsoft.Network/publicIPAddresses"]
    }
  })
}

# Managed Identity

resource "azurerm_user_assigned_identity" "monitoring" {
  name                = "id-lz-monitoring"
  location            = var.location
  resource_group_name = var.hub_resource_group_name

  tags = var.tags
}

# Least-privilege RBAC

resource "azurerm_role_assignment" "reader" {
  for_each = var.resource_group_ids

  scope                = each.value
  role_definition_name = "Reader"
  principal_id         = azurerm_user_assigned_identity.monitoring.principal_id
  principal_type       = "ServicePrincipal"
}
