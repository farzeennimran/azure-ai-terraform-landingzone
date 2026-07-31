###############################################################################
# Core (shared by hub and spoke)
###############################################################################

variable "subscription_id" {
  description = "Azure subscription ID to deploy into."
  type        = string
}

variable "org" {
  description = "Organisation / business-unit prefix used in resource names."
  type        = string
  default     = "bh"
}

variable "environment" {
  description = "Environment code used in resource names."
  type        = string
  default     = "prd"

  validation {
    condition     = contains(["dev", "tst", "stg", "prd"], var.environment)
    error_message = "environment must be one of: dev, tst, stg, prd."
  }
}

variable "location" {
  description = "Azure region for all resources."
  type        = string
  default     = "UAE North"
}

variable "tags" {
  description = "Additional tags merged on top of the common tags."
  type        = map(string)
  default     = {}
}

###############################################################################
# Hub — networking
###############################################################################

variable "hub_vnet_address_space" {
  description = "Address space for the hub virtual network."
  type        = list(string)
  default     = ["10.0.0.0/24"]
}

variable "bastion_subnet_prefix" {
  description = "CIDR for AzureBastionSubnet (>= /26)."
  type        = string
  default     = "10.0.0.0/26"
}

variable "gateway_subnet_prefix" {
  description = "CIDR for GatewaySubnet (>= /27)."
  type        = string
  default     = "10.0.0.64/27"
}

variable "dns_inbound_subnet_prefix" {
  description = "CIDR for the DNS resolver inbound subnet (/28 recommended)."
  type        = string
  default     = "10.0.0.96/28"
}

variable "dns_outbound_subnet_prefix" {
  description = "CIDR for the DNS resolver outbound subnet (/28 recommended)."
  type        = string
  default     = "10.0.0.112/28"
}

###############################################################################
# Hub — Bastion / VPN Gateway / Network Watcher
###############################################################################

variable "deploy_bastion" {
  description = "Whether to deploy Azure Bastion."
  type        = bool
  default     = true
}

variable "bastion_sku" {
  description = "Azure Bastion SKU (Basic, Standard, Premium)."
  type        = string
  default     = "Standard"
}

variable "deploy_vpn_gateway" {
  description = "Whether to deploy the VPN Gateway (creation takes 30-45 minutes)."
  type        = bool
  default     = true
}

variable "vpn_gateway_sku" {
  description = "VPN Gateway SKU. Only AZ SKUs (VpnGw1AZ-VpnGw5AZ) are accepted by Azure for new gateways."
  type        = string
  default     = "VpnGw1AZ"
}

variable "vpn_gateway_pip_zones" {
  description = "Availability zones for the VPN Gateway public IP. [\"1\",\"2\",\"3\"] = zone-redundant; empty for regions without zones."
  type        = list(string)
  default     = ["1", "2", "3"]
}

variable "deploy_network_watcher" {
  description = "Whether to create a Network Watcher. Azure allows only one per region per subscription and often auto-creates it, so disable this if one already exists (or import it)."
  type        = bool
  default     = true
}

###############################################################################
# Hub — DNS resolver / private DNS zones
###############################################################################

variable "dns_forwarding_rules" {
  description = "Conditional DNS forwarding rules for the resolver ruleset, keyed by rule name."
  type = map(object({
    domain  = string
    enabled = optional(bool, true)
    target_dns_servers = list(object({
      ip_address = string
      port       = optional(number, 53)
    }))
  }))
  default = {}
}

variable "private_dns_zones" {
  description = "Private DNS zones to create and link, keyed by short name (matches the spoke private endpoint zone keys)."
  type        = map(string)
  default = {
    blob              = "privatelink.blob.core.windows.net"
    vault             = "privatelink.vaultcore.azure.net"
    openai            = "privatelink.openai.azure.com"
    cognitiveservices = "privatelink.cognitiveservices.azure.com"
    amlapi            = "privatelink.api.azureml.ms"
    amlnotebooks      = "privatelink.notebooks.azure.net"
  }
}

###############################################################################
# Hub — governance
###############################################################################

variable "role_assignments" {
  description = "Role assignments keyed by an arbitrary name."
  type = map(object({
    scope                = string
    role_definition_name = string
    principal_id         = string
    principal_type       = optional(string)
  }))
  default = {}
}

variable "policy_assignments" {
  description = "Subscription-scoped policy / initiative assignments keyed by name."
  type = map(object({
    policy_definition_id = string
    display_name         = optional(string)
    description          = optional(string)
    parameters           = optional(string)
    location             = optional(string)
    identity_type        = optional(string)
  }))
  default = {}
}

variable "defender_plans" {
  description = "Microsoft Defender for Cloud plans keyed by resource type, with tier Free or Standard."
  type        = map(string)
  default     = {}
}

variable "defender_security_contact" {
  description = "Optional Defender for Cloud security contact."
  type = object({
    email               = string
    phone               = optional(string)
    alert_notifications = optional(bool, true)
    alerts_to_admins    = optional(bool, true)
  })
  default = null
}

###############################################################################
# Spoke — networking
###############################################################################

variable "spoke_vnet_address_space" {
  description = "Address space for the spoke virtual network (RFC 1918 only)."
  type        = list(string)
  default     = ["192.168.0.0/16"]
}

variable "agent_subnet_prefix" {
  description = "CIDR for the Foundry Agent Service subnet (delegated to Microsoft.App/environments; /27 or larger)."
  type        = string
  default     = "192.168.0.0/24"
}

variable "private_endpoint_subnet_prefix" {
  description = "CIDR for the spoke private endpoint subnet."
  type        = string
  default     = "192.168.1.0/24"
}

variable "jumpbox_subnet_prefix" {
  description = "CIDR for the build agents / jump box subnet."
  type        = string
  default     = "192.168.2.0/24"
}

variable "spoke_dns_servers" {
  description = "Custom DNS servers for the spoke VNet (e.g. the hub resolver inbound IP). Empty uses Azure-provided DNS with the linked private DNS zones."
  type        = list(string)
  default     = []
}

variable "jumpbox_ssh_source_prefixes" {
  description = "Explicit source CIDRs allowed to SSH into the jump box subnet (e.g. the hub Bastion subnet). Empty creates no SSH rule."
  type        = list(string)
  default     = []
}

###############################################################################
# Spoke — Azure OpenAI
###############################################################################

variable "openai_sku_name" {
  description = "SKU for the Azure OpenAI account."
  type        = string
  default     = "S0"
}

variable "openai_deployments" {
  description = "Model deployments to create on the Azure OpenAI account, keyed by deployment name."
  type = map(object({
    format       = string
    name         = string
    version      = optional(string)
    sku_name     = optional(string, "GlobalStandard")
    sku_capacity = optional(number)
  }))
  default = {}
}

###############################################################################
# Spoke — jump boxes
###############################################################################

variable "jumpbox_count" {
  description = "Number of jump box / build agent VMs to create. 0 disables them."
  type        = number
  default     = 0
}

variable "jumpbox_vm_size" {
  description = "VM size for the jump box / build agents."
  type        = string
  default     = "Standard_B2s"
}

variable "jumpbox_admin_username" {
  description = "Admin username for the jump box VMs."
  type        = string
  default     = "azureuser"
}

variable "jumpbox_admin_ssh_public_key" {
  description = "SSH public key for the jump box admin user. Required when jumpbox_count > 0."
  type        = string
  default     = ""
}

###############################################################################
# Hub <-> Spoke peering
###############################################################################

variable "enable_gateway_transit" {
  description = "Let the spoke use the hub VPN Gateway (sets gateway transit on the hub peering and use-remote-gateways on the spoke peering). Requires deploy_vpn_gateway = true."
  type        = bool
  default     = false
}
