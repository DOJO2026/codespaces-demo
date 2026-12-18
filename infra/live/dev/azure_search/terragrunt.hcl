include "root" {
  path = find_in_parent_folders("root.hcl")
}

dependency "resource_group" {
  config_path = "../resource_group"

  mock_outputs = {
    RESOURCE_GROUP_NAME = "mock-resource-group"
    LOCATION             = "eastus2"
  }
  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan", "apply", "destroy"]
  mock_outputs_merge_strategy_with_state  = "shallow"
}

terraform {
  source = "../../../modules/azure_search"
}

inputs = {

  # Must be globally unique. Comes from a GitHub secret, same pattern as
  # TF_VAR_BACKEND_APP_NAME.
  NAME = get_env("TF_VAR_SEARCH_SERVICE_NAME")

  RESOURCE_GROUP_NAME = dependency.resource_group.outputs.RESOURCE_GROUP_NAME

  # No LOCATION input here anymore - it's hardcoded to "eastus" directly in
  # the module (infra/modules/azure_search/main.tf) since eastus2 keeps
  # running out of capacity for Search.

  SKU = "basic"

  TAGS = {
    Environment = "DEV"
    Project     = "Codespaces-Demo"
    Owner       = "DOJO2026"
  }

}
