# Terraform + Azure + GitHub Actions

Infrastructure as Code setup that provisions an Azure Web App and deploys a
Node.js application to it, driven entirely from this repository.

## What it provisions

| Resource | Purpose |
|---|---|
| `azurerm_resource_group` | Container for everything below |
| `azurerm_service_plan` | Linux App Service plan, `F1` (free tier) |
| `azurerm_linux_web_app` | The web app itself, Node.js runtime |
| `azurerm_app_service_source_control` | Pulls the application code from GitHub |
| `random_integer` | Suffix that keeps resource names globally unique |

The deployed application is [ContactBook](https://github.com/nakov/ContactBook) —
a Node.js / Express app with no database.

## Layout

```
main.tf             resources and provider configuration
variables.tf        variable declarations (name, type, description)
terraform.tfvars    values for those variables
outputs.tf          app URL and outbound IP addresses
.github/workflows/  CI pipelines
```

## State

State is kept in an Azure Storage container rather than locally, so that the
pipeline and a developer's machine share one view of the infrastructure, and
so that concurrent applies are blocked by a blob lease.

```hcl
backend "azurerm" {
  resource_group_name  = "tfstate-rg"
  storage_account_name = "tfstatestanislav"
  container_name       = "tfstate"
  key                  = "terraform.tfstate"
}
```

## Pipelines

**`terraform-test.yml`** — runs on every push and pull request to `main`.
Initialises with `-backend=false`, checks formatting and validates the
configuration. It is given no Azure credentials, because it needs none.

**`terraform-apply.yml`** — triggered manually. Two jobs: the first writes a
plan to a file and uploads it as an artifact, the second downloads that exact
plan and applies it. Authentication uses a service principal, supplied through
the `ARM_CLIENT_ID`, `ARM_CLIENT_SECRET`, `ARM_SUBSCRIPTION_ID` and
`ARM_TENANT_ID` repository secrets.

## Running it locally

```bash
az login
terraform init
terraform plan
terraform apply
terraform destroy
```

## Notes

- `F1` is a free plan and does not support `always_on`, which is why the site
  configuration sets it to `false`.
- `use_manual_integration = true` is required when deploying from a public
  repository that is not your own.
- The backend resources (storage account and container) are created outside
  this configuration, since the state has to live somewhere before Terraform
  can manage anything.
