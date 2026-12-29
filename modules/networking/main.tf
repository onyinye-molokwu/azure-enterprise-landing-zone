locals {
  networks = {
    hub = {
      address_space = "10.0.0.0/16"
      subnet_name   = "snet-shared-services"
      subnet_prefix = "10.0.1.0/24"
    }
    prod = {
      address_space = "10.1.0.0/16"
      subnet_name   = "snet-prod-workload"
      subnet_prefix = "10.1.1.0/24"
    }
    dev = {
      address_space = "10.2.0.0/16"
      subnet_name   = "snet-dev-workload"
      subnet_prefix = "10.2.1.0/24"
    }
  }

  spokes = toset(["prod", "dev"])
}

# Resource Groups

resource "azurerm_resource_group" "network" {
  for_each = local.networks

  name     = "rg-lz-${each.key}"
  location = var.location

  tags = merge(var.tags, {
    Environment = each.key
  })
}

# Virtual Networks

resource "azurerm_virtual_network" "network" {
  for_each = local.networks

  name                = "vnet-${each.key}"
  location            = var.location
  resource_group_name = azurerm_resource_group.network[each.key].name
  address_space       = [each.value.address_space]

  tags = merge(var.tags, {
    Environment = each.key
  })
}

# Subnets

resource "azurerm_subnet" "network" {
  for_each = local.networks

  name                 = each.value.subnet_name
  resource_group_name  = azurerm_resource_group.network[each.key].name
  virtual_network_name = azurerm_virtual_network.network[each.key].name
  address_prefixes     = [each.value.subnet_prefix]
}

# Network Security Groups

resource "azurerm_network_security_group" "network" {
  for_each = local.networks

  name                = "nsg-${each.key}"
  location            = var.location
  resource_group_name = azurerm_resource_group.network[each.key].name

  security_rule {
    name                       = "Deny-Internet-Inbound"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "Internet"
    destination_address_prefix = "*"
  }

  tags = merge(var.tags, {
    Environment = each.key
  })
}

# Associate NSGs with Subnets

resource "azurerm_subnet_network_security_group_association" "network" {
  for_each = local.networks

  subnet_id = azurerm_subnet.network[each.key].id

  network_security_group_id = azurerm_network_security_group.network[each.key].id
}

# Hub-to-Spoke Peering

resource "azurerm_virtual_network_peering" "hub_to_spoke" {
  for_each = local.spokes

  name                      = "hub-to-${each.key}"
  resource_group_name       = azurerm_resource_group.network["hub"].name
  virtual_network_name      = azurerm_virtual_network.network["hub"].name
  remote_virtual_network_id = azurerm_virtual_network.network[each.key].id

  allow_virtual_network_access = true
  allow_forwarded_traffic      = false
  allow_gateway_transit        = false
  use_remote_gateways          = false
}

# Spoke-to-Hub Peering

resource "azurerm_virtual_network_peering" "spoke_to_hub" {
  for_each = local.spokes

  name                      = "${each.key}-to-hub"
  resource_group_name       = azurerm_resource_group.network[each.key].name
  virtual_network_name      = azurerm_virtual_network.network[each.key].name
  remote_virtual_network_id = azurerm_virtual_network.network["hub"].id

  allow_virtual_network_access = true
  allow_forwarded_traffic      = false
  allow_gateway_transit        = false
  use_remote_gateways          = false
}
