include "root" {
  path = find_in_parent_folders("root.hcl")
}

# Sin este bloque, Terragrunt no sabe que azure_openai depende de
# resource_group y los corre en paralelo. En una recreacion completa (cuando
# resource_group todavia no existe) esto provoca una condicion de carrera:
# azure_openai intenta crear la cuenta de Cognitive Services antes de que el
# resource group termine de crearse -> "ResourceGroupNotFound".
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
  source = "../../../modules/azure_openai"
}

inputs = {
  NAME                = get_env("TF_VAR_OPENAI_ACCOUNT_NAME")
  RESOURCE_GROUP_NAME = dependency.resource_group.outputs.RESOURCE_GROUP_NAME
  LOCATION            = dependency.resource_group.outputs.LOCATION

  SKU_NAME = "S0"

  DEPLOYMENT_NAME = "chat-deployment"
  MODEL_NAME      = "gpt-4.1-mini"
  MODEL_VERSION   = "2025-04-14"
  MODEL_CAPACITY  = 20

  PROJECT_NAME         = "dojo2026-project"
  PROJECT_DISPLAY_NAME = "DOJO 2026 Foundry Project"

  EMBEDDING_DEPLOYMENT_NAME = "embedding-deployment"
  EMBEDDING_MODEL_NAME      = "text-embedding-ada-002"
  EMBEDDING_MODEL_VERSION   = "2"
  EMBEDDING_MODEL_CAPACITY  = 10

  TAGS = {
    Environment = "DEV"
    Project     = "Codespaces-Demo"
    Owner       = "DOJO2026"
  }
}
