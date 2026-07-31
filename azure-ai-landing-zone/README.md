# Azure AI Landing Zone — Hub + Spoke (Terraform)

A single Terraform root that deploys **both** the hub and the spoke of the Azure
AI landing zone in **UAE North**, with **VNet peering** between them. The hub
provides shared connectivity and DNS; the spoke hosts Azure OpenAI and Azure AI
Foundry behind private endpoints.

![Terraform](https://img.shields.io/badge/Terraform-%3E%3D1.5-844FBA?logo=terraform&logoColor=white)
![Azure Provider](https://img.shields.io/badge/azurerm-~%3E4.0-0078D4?logo=microsoftazure&logoColor=white)

---

## Layout

The two previously-separate configurations are now one root. Hub resources are
declared in `hub.tf`, spoke resources in `spoke.tf`, shared naming/tags in
`locals.tf`, and every module lives under a single `modules/` folder.

```
.
├── hub.tf             # Hub RG + hub modules + hub->spoke peering
├── spoke.tf           # Spoke RG + spoke modules + spoke->hub peering
├── locals.tf          # Shared naming, tags, linked-VNet list, PE map
├── variables.tf       # All inputs (hub + spoke + peering)
├── outputs.tf         # Hub + spoke + peering outputs
├── providers.tf       # azurerm provider
├── versions.tf        # azurerm + random
├── terraform.tfvars   # Example values
└── modules/
    ├── hub-networking/        # Hub VNet + Bastion/Gateway/DNS-resolver subnets
    ├── bastion/
    ├── vpn-gateway/
    ├── dns-private-resolver/
    ├── private-dns-zones/
    ├── network-watcher/
    ├── role-assignments/
    ├── policy-assignments/
    ├── defender/
    ├── spoke-networking/      # Spoke VNet + agent/PE/jumpbox subnets + NSGs
    ├── cognitive-account/     # Azure OpenAI
    ├── ai-foundry/            # Foundry hub + project + storage + key vault
    ├── private-endpoint/      # Reusable private endpoint
    ├── jumpbox/               # Optional build agent
    └── vnet-peering/          # Reusable one-direction peering
```

The two original `networking` modules are now `hub-networking` and
`spoke-networking` (they had the same name but different contents). Everything is
driven from **two resource groups** — `bh-prd-uaen-hub-rg` and
`bh-prd-uaen-spoke-rg` — created in the same apply.

## Peering

Two peerings are created with the reusable `vnet-peering` module:

- **hub → spoke** (`hub.tf`) — `allow_gateway_transit` follows
  `enable_gateway_transit`.
- **spoke → hub** (`spoke.tf`) — `use_remote_gateways` follows
  `enable_gateway_transit`, and it depends on the VPN Gateway module so it waits
  for the gateway when transit is enabled.

By default `enable_gateway_transit = false`, so the peering is a plain VNet
peering. Set it to `true` (with `deploy_vpn_gateway = true`) once the gateway is
up to let the spoke route through the hub's VPN Gateway.

## How the hub and spoke wire together

Because both sides are now in one configuration, the cross-references are
internal — you no longer copy IDs between two states:

- The hub's **private DNS zones** are linked to both the hub and the spoke VNets,
  and the spoke's **private endpoints bind to those zones automatically**
  (`module.private_dns_zones.zone_ids`), so private resolution works out of the
  box with Azure-provided DNS.
- The **DNS Private Resolver** is also linked to both VNets. To route the spoke's
  DNS through the resolver instead of the linked zones, set `spoke_dns_servers`
  to the resolver inbound IP (`cidrhost(dns_inbound_subnet_prefix, 4)`, i.e.
  `10.0.0.100` with the defaults).

## Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/downloads) **>= 1.5**
- [Azure CLI](https://learn.microsoft.com/cli/azure/install-azure-cli)
- Permission to create the resources, and (for Defender/policy) to change
  subscription-level settings
- Resource providers registered: `Microsoft.Network`, `Microsoft.App`,
  `Microsoft.CognitiveServices`, `Microsoft.MachineLearningServices`,
  `Microsoft.Storage`, `Microsoft.KeyVault`, `Microsoft.Compute`,
  `Microsoft.Security`

## Usage

```bash
az login
az account set --subscription "<your-subscription-id>"

# Edit terraform.tfvars: set subscription_id and review network/DNS values.
terraform init
terraform plan
terraform apply
```

## Key inputs

Hub and spoke address spaces are separate variables so they don't overlap:
`hub_vnet_address_space` (default `10.0.0.0/24`) and `spoke_vnet_address_space`
(default `192.168.0.0/16`). Other notable inputs:

| Name | Purpose | Default |
| --- | --- | --- |
| `enable_gateway_transit` | Spoke uses the hub VPN Gateway | `false` |
| `deploy_bastion` / `deploy_vpn_gateway` / `deploy_network_watcher` | Toggle the pricey/slow/one-per-region resources | `true` |
| `vpn_gateway_sku` | AZ SKUs only (`VpnGw1AZ`…`VpnGw5AZ`) | `"VpnGw1AZ"` |
| `vpn_gateway_pip_zones` | Zone-redundant gateway public IP | `["1","2","3"]` |
| `openai_deployments` | Azure OpenAI model deployments | `{}` |
| `jumpbox_count` + `jumpbox_admin_ssh_public_key` + `jumpbox_ssh_source_prefixes` | Opt-in build agent | `0` / `""` / `[]` |
| `role_assignments` / `policy_assignments` / `defender_plans` | Governance (no-op by default) | `{}` |

Outputs are prefixed `hub_*` and `spoke_*` to avoid collisions, plus
`peering_ids`, `dns_resolver_inbound_ip`, and `private_dns_zone_ids`.

## Caveats

- **VPN Gateway** takes 30–45 min and bills hourly; Azure only accepts AZ SKUs,
  and the gateway public IP is created zone-redundant to match. Set
  `deploy_vpn_gateway = false` to skip it while iterating.
- **Network Watcher** — only one per region per subscription is allowed and Azure
  often auto-creates it; set `deploy_network_watcher = false` (or import the
  existing one) if you hit a conflict.
- **Defender and policy assignments are subscription-scoped** and default to
  no-op; only what you specify is created.
- **Foundry Agent Service capability host** is not created (the `azurerm`
  provider doesn't cover it yet); the delegated agent subnet it needs is. A fully
  private Foundry hub may need a post-deploy `az ml workspace provision-network`
  step.
- **Soft-delete** — deleted Azure OpenAI accounts and key vaults linger
  (purge-protected vaults for the retention period). Tear down with `terraform
  destroy` rather than deleting resource groups by hand.
- **Not applied here.** Everything was verified against the `azurerm` v4 docs and
  parses/validates locally; run `terraform init && terraform validate &&
  terraform plan` before applying.

## Working with this repo on GitHub

Suggested `.gitignore`:

```gitignore
**/.terraform/*
*.tfstate
*.tfstate.*
crash.log
crash.*.log
*.auto.tfvars
secrets.tfvars
```

Commit `.terraform.lock.hcl`; keep real subscription IDs, principal object IDs,
and SSH keys out of version control. Use a remote backend for team use.

## Cleanup

```bash
terraform destroy
```
