# Permiso opcional para que la identidad administrada de este App Service
# pueda LEER una cuenta de Cognitive Services (Azure OpenAI) - lo necesita
# el backend para GET /api/v1/estados/modelos, que consulta los
# deployments en vivo via DefaultAzureCredential + CognitiveServicesManagementClient.
# Si no se pasa COGNITIVE_SERVICES_ACCOUNT_ID, este recurso simplemente no
# se crea (count = 0) - por eso el frontend, que no pasa esta variable, no
# se ve afectado.
variable "COGNITIVE_SERVICES_ACCOUNT_ID" {
  type    = string
  default = null
}

resource "azurerm_role_assignment" "cognitive_services_reader" {
  count = var.COGNITIVE_SERVICES_ACCOUNT_ID != null ? 1 : 0

  scope                = var.COGNITIVE_SERVICES_ACCOUNT_ID
  role_definition_name = "Reader"
  principal_id         = azurerm_linux_web_app.this.identity[0].principal_id

  # La identidad administrada se acaba de crear en este mismo apply - sin
  # esto, Azure AD a veces no ha propagado el principal todavia y el role
  # assignment falla con "PrincipalNotFound" por una pura carrera de
  # tiempos, no por un problema real.
  skip_service_principal_aad_check = true
}
