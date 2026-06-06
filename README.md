# Terraform Azure Deployment with OIDC and Reused Module

This repository demonstrates a GitHub Actions workflow for Terraform that:

- prepares GitHub Actions to use OIDC authentication for Azure
- reuses a Terraform module from a root module repository
- deploys an Azure resource group

## What this repo contains

- `main.tf` - Terraform provider configuration
- `rg.tf` - module invocation for Azure resource group deployment
- `variables.tf` - default variable definitions
- `terraform.tfvars` - environment-specific variable values
- `.github/workflows/terraform.yml` - CI workflow for init/plan/apply

## OIDC authentication in GitHub Actions

The workflow is configured to allow GitHub Actions to request an OIDC token:

```yaml
permissions:
  id-token: write
  contents: read
```

This enables GitHub to exchange an OIDC token with Azure if the Azure login action is configured for federated identity.

### Workflow behavior

- `azure/login@v2` is used in the workflow.
- `id-token: write` is required so the runner can request an OIDC token.
- The workflow also includes SSH setup for module checkout from GitHub.

### Secrets used

The workflow depends on these repository secrets:

- `AZURE_CLIENT_ID`
- `AZURE_TENANT_ID`
- `AZURE_SUBSCRIPTION_ID`
- `MODULE_REPO_SSH_KEY`

> Note: If you want true OIDC-based Azure authentication, configure Azure AD federated credentials for the GitHub Actions app and use `azure/login` with the OIDC token flow. The workflow is already set up to allow the OIDC token request.

## Reusing a Terraform module from a root repo

The `rg.tf` file reuses a remote module from another repository:

```hcl
module "rg" {
  source = "git::ssh://git@github.com/Codewith-Mohit/tf-root-modules.git//modules/resource_group"
  resource_group_name = var.resource_group_name
  location            = var.location
}
```

### Why this works

- `git::ssh://...` tells Terraform to download the module over SSH.
- `//modules/resource_group` selects the `modules/resource_group` subdirectory inside the remote repo.
- This allows you to keep reusable Terraform module code in `tf-root-modules` and invoke it from this repo.

## Variables

The repo declares the following variables in `variables.tf`:

- `location` - Azure region where resources are created
- `resource_group_name` - resource group name
- `subscription_id` - Azure subscription ID

The values in `terraform.tfvars` are currently:

```hcl
resource_group_name = "rg-development-1"
location            = "westeurope"
```

The GitHub Actions workflow passes `TF_VAR_subscription_id` from the secret `AZURE_SUBSCRIPTION_ID`.

## Running locally

```bash
terraform init
terraform plan
terraform apply -auto-approve
```

## Notes

- The workflow is designed to run on `ubuntu-latest`.
- The module reference is remote and requires SSH access with `MODULE_REPO_SSH_KEY`.
- The current `main.tf` provider has `use_oidc` commented out; the GitHub Actions workflow is the place where OIDC is enabled by permissions.
