# Centralized Log Analytics Workspace

resource "azurerm_log_analytics_workspace" "main" {
  name                = "law-enterprise-landing-zone"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = "PerGB2018"
  retention_in_days   = 30
  daily_quota_gb      = 0.1

  tags = var.tags
}

# Subscription Activity Logs

resource "azurerm_monitor_diagnostic_setting" "activity_logs" {
  name                       = "diag-lz-activity-logs"
  target_resource_id         = "/subscriptions/${var.subscription_id}"
  log_analytics_workspace_id = azurerm_log_analytics_workspace.main.id

  enabled_log {
    category = "Administrative"
  }

  enabled_log {
    category = "Security"
  }

  enabled_log {
    category = "Policy"
  }

  enabled_log {
    category = "Alert"
  }
}
