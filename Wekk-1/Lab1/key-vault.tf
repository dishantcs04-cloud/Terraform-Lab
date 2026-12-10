data "azurerm_client_config" "current" {
}

data "http" "whatsmyIp" {
  url = "https://api.ipify.org"

}

resource "azurerm_key_vault" "key-vault" {
  #checkov:skip=CKV2_AZURE_32:Lab reads vault from laptop, protected by IP firewall instead of private endpoint
  name                       = "kv-w2-mohmoh-4313"
  location                   = azurerm_resource_group.rg-w1-spokes.location
  resource_group_name        = azurerm_resource_group.rg-w1-spokes.name
  rbac_authorization_enabled = true
  tenant_id                  = data.azurerm_client_config.current.tenant_id
  soft_delete_retention_days = 7
  purge_protection_enabled   = true

  sku_name = "standard"

  network_acls {
    default_action = "Deny"
    bypass         = "None"
    ip_rules       = [data.http.whatsmyIp.response_body]
  }

  lifecycle {
    prevent_destroy = true
  }

}

resource "azurerm_role_assignment" "me-secrets-officer" {
  scope                = azurerm_key_vault.key-vault.id
  role_definition_name = "Key Vault Secrets Officer"
  principal_id         = data.azurerm_client_config.current.object_id
}


resource "random_password" "password" {
  length           = 20
  special          = true
  override_special = "!#$%&*()-_=+[]{}<>:?"
  lifecycle {
    prevent_destroy = true
  }
}

resource "azurerm_key_vault_secret" "kv-secret" {
  name            = "db-password"
  key_vault_id    = azurerm_key_vault.key-vault.id
  value           = random_password.password.result
  depends_on      = [azurerm_role_assignment.me-secrets-officer]
  content_type    = "text/plain"
  expiration_date = "2030-12-30T20:00:00Z"
  lifecycle {
    prevent_destroy = true
  }
}

resource "azurerm_user_assigned_identity" "id-w2-pipeline" {
  location            = azurerm_resource_group.rg-w1-spokes.location
  name                = "id-w2-pipeline"
  resource_group_name = azurerm_resource_group.rg-w1-spokes.name
}

resource "azurerm_role_assignment" "id-secrets-user" {
  scope                = azurerm_key_vault.key-vault.id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = azurerm_user_assigned_identity.id-w2-pipeline.principal_id
}