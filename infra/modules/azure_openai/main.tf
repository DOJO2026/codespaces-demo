resource "azurerm_cognitive_account" "this" {
  name                = var.NAME
  location            = var.LOCATION
  resource_group_name = var.RESOURCE_GROUP_NAME

  kind     = "AIServices"
  sku_name = var.SKU_NAME

  # Requerido por Azure para poder crear Proyectos de Foundry dentro de
  # esta cuenta (sin esto: "Account must set CustomSubDomainName before
  # creating projects"). Usamos el mismo nombre de la cuenta porque ya es
  # unico en Azure.
  custom_subdomain_name = var.NAME

  public_network_access_enabled = true
  project_management_enabled    = true

  identity {
    type = "SystemAssigned"
  }

  tags = var.TAGS
}

resource "azurerm_cognitive_account_project" "this" {
  name                 = var.PROJECT_NAME
  cognitive_account_id = azurerm_cognitive_account.this.id
  location             = azurerm_cognitive_account.this.location
  display_name         = var.PROJECT_DISPLAY_NAME
  description          = "Proyecto de Azure AI Foundry para ${var.NAME}"

  identity {
    type = "SystemAssigned"
  }

  # Sin esto, Terraform crea el Project en paralelo con los 2 deployments
  # (ninguno depende del otro explicitamente, solo de la cuenta). Eso hace
  # que a veces el Project choque con un 409 "Another operation is in
  # progress on the resource" mientras Azure todavia esta terminando una
  # operacion de deployment sobre la misma cuenta. Forzar el orden reduce
  # la ventana de conflicto.
  depends_on = [
    azurerm_cognitive_deployment.this,
    azurerm_cognitive_deployment.embedding,
  ]
}

resource "azurerm_cognitive_deployment" "this" {
  name                 = var.DEPLOYMENT_NAME
  cognitive_account_id = azurerm_cognitive_account.this.id

  model {
    format  = "OpenAI"
    name    = var.MODEL_NAME
    version = var.MODEL_VERSION
  }

  sku {
    name     = "GlobalStandard"
    capacity = var.MODEL_CAPACITY
  }
}

resource "azurerm_cognitive_deployment" "embedding" {
  name                 = var.EMBEDDING_DEPLOYMENT_NAME
  cognitive_account_id = azurerm_cognitive_account.this.id

  model {
    format  = "OpenAI"
    name    = var.EMBEDDING_MODEL_NAME
    version = var.EMBEDDING_MODEL_VERSION
  }

  sku {
    name     = "GlobalStandard"
    capacity = var.EMBEDDING_MODEL_CAPACITY
  }
}
