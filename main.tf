module "networking" {
  source = "./modules/networking"

  location = var.location
  tags     = var.tags
}

module "governance" {
  source = "./modules/governance"

  resource_group_ids      = module.networking.resource_group_ids
  hub_resource_group_name = module.networking.resource_group_names["hub"]
  location                = var.location
  tags                    = var.tags
}

module "monitoring" {
  source = "./modules/monitoring"

  location            = var.location
  resource_group_name = module.networking.resource_group_names["hub"]
  subscription_id     = var.subscription_id
  tags                = var.tags
}
