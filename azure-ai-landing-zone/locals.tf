locals {
  # ---------------------------------------------------------------------------
  # Naming convention (shared by hub and spoke)
  #   Pattern: {org}-{environment}-{region}-{service}
  #   Example: bh-prd-uaen-hub-vnet  /  bh-prd-uaen-spoke-rg
  # ---------------------------------------------------------------------------
  region_codes = {
    "UAE North"    = "uaen"
    "UAE Central"  = "uaec"
    "East US"      = "eus"
    "East US 2"    = "eus2"
    "West Europe"  = "weu"
    "North Europe" = "neu"
  }
  region_code = local.region_codes[var.location]

  name_prefix               = "${var.org}-${var.environment}-${local.region_code}"
  hub_resource_group_name   = "${local.name_prefix}-hub-rg"
  spoke_resource_group_name = "${local.name_prefix}-spoke-rg"

  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  environment_names = {
    dev = "Development"
    tst = "Test"
    stg = "Staging"
    prd = "Production"
  }

  common_tags = merge(
    {
      Environment = local.environment_names[var.environment]
      ManagedBy   = "Terraform"
      Workload    = "AI-LandingZone"
    },
    var.tags,
  )

  # ---------------------------------------------------------------------------
  # VNets that the hub's private DNS zones and DNS resolver ruleset are linked
  # to. Both hub and spoke are linked so private endpoints resolve on either.
  # ---------------------------------------------------------------------------
  linked_vnet_ids = [
    module.hub_networking.vnet_id,
    module.spoke_networking.vnet_id,
  ]

  # ---------------------------------------------------------------------------
  # Spoke private endpoints. Keys are static; values reference module outputs.
  # dns_zone_keys map into the hub's private DNS zone outputs.
  # ---------------------------------------------------------------------------
  private_endpoints = {
    "openai" = {
      resource_id       = module.openai.resource_id
      subresource_names = ["account"]
      dns_zone_keys     = ["openai", "cognitiveservices"]
    }
    "foundry-hub" = {
      resource_id       = module.ai_foundry.hub_id
      subresource_names = ["amlworkspace"]
      dns_zone_keys     = ["amlapi", "amlnotebooks"]
    }
    "foundry-storage" = {
      resource_id       = module.ai_foundry.storage_account_id
      subresource_names = ["blob"]
      dns_zone_keys     = ["blob"]
    }
    "foundry-kv" = {
      resource_id       = module.ai_foundry.key_vault_id
      subresource_names = ["vault"]
      dns_zone_keys     = ["vault"]
    }
  }
}
