data "azurerm_policy_definition" "policy" {
  display_name = "Allowed locations"
}

data "azurerm_policy_definition" "tag" {
  display_name = "Require a tag on resources"
}



resource "azurerm_resource_group" "rg-w2-policy" {
  name     = "rg-w2-policy"
  location = "canadacentral"
}

resource "azurerm_resource_group_policy_assignment" "rg-w2-policy" {
  name                 = "rg-w2-policy"
  resource_group_id    = azurerm_resource_group.rg-w2-policy.id
  policy_definition_id = data.azurerm_policy_definition.policy.id

  parameters = jsonencode({
    "listOfAllowedLocations" : {
      value : ["canadacentral"]
    }
  })
}

resource "azurerm_resource_group_policy_assignment" "require-tag" {
  name                 = "require-tag"
  resource_group_id    = azurerm_resource_group.rg-w2-policy.id
  policy_definition_id = data.azurerm_policy_definition.tag.id

  parameters = jsonencode({
    "tagName" : {
      "value" : "environment"
    }
  })
}