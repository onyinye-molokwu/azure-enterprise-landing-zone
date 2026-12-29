output "resource_group_names" {
  value = {
    for key, rg in azurerm_resource_group.network :
    key => rg.name
  }
}

output "resource_group_ids" {
  value = {
    for key, rg in azurerm_resource_group.network :
    key => rg.id
  }
}

output "vnet_ids" {
  value = {
    for key, vnet in azurerm_virtual_network.network :
    key => vnet.id
  }
}

output "subnet_ids" {
  value = {
    for key, subnet in azurerm_subnet.network :
    key => subnet.id
  }
}

output "nsg_ids" {
  value = {
    for key, nsg in azurerm_network_security_group.network :
    key => nsg.id
  }
}
