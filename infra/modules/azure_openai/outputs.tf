output "ENDPOINT" {
  value = azurerm_cognitive_account.this.endpoint
}

output "PRIMARY_KEY" {
  value     = azurerm_cognitive_account.this.primary_access_key
  sensitive = true
}

output "DEPLOYMENT_NAME" {
  value = azurerm_cognitive_deployment.this.name
}

output "EMBEDDING_DEPLOYMENT_NAME" {
  value = azurerm_cognitive_deployment.embedding.name
}

output "ACCOUNT_NAME" {
  value = azurerm_cognitive_account.this.name
}

output "ACCOUNT_ID" {
  value = azurerm_cognitive_account.this.id
}

output "PROJECT_ID" {
  value = azurerm_cognitive_account_project.this.id
}

output "PROJECT_NAME" {
  value = azurerm_cognitive_account_project.this.name
}
