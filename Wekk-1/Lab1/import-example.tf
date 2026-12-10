// =====================================================================
// LAB 4, DRILL 1 + 2: IMPORT and MOVED (example only, all commented out)
//
// Why commented out: the route table doesn't exist in Azure. An import
// block pointing at a missing resource makes `terraform plan` fail.
// To try it for real: create rt-imported in the portal, then uncomment.
// =====================================================================


// ---------------------------------------------------------------------
// STEP 1: the import block
//
// "There is already a route table in Azure at this ID.
//  Put it in my state under the address azurerm_route_table.rt-imported."
//
//   to = the Terraform address it will live at (type.label)
//   id = the real Azure resource ID (portal > resource > Properties > Resource ID)
//
// The subscription ID comes from a variable, not typed in, so it never
// lands in Git. Set it in your shell: export TF_VAR_subscription_id=$ARM_SUBSCRIPTION_ID
// ---------------------------------------------------------------------

# variable "subscription_id" {
#   type = string
# }

# import {
#   to = azurerm_route_table.rt-imported
#   id = "/subscriptions/${var.subscription_id}/resourceGroups/rg-w1-spokes/providers/Microsoft.Network/routeTables/rt-imported"
# }


// ---------------------------------------------------------------------
// STEP 2: the resource block
//
// The import block only says WHERE. Terraform also needs code describing
// WHAT the resource looks like. Two ways to get it:
//
//   a) Let Terraform write it:  terraform plan -generate-config-out=generated.tf
//   b) Write it yourself, like below.
//
// The code must match the portal exactly. If it doesn't, plan shows
// "1 to import, 1 to change" -> fix the CODE until it says 0 to change.
// Never "fix" the real resource to match the code.
// ---------------------------------------------------------------------

# resource "azurerm_route_table" "rt-imported" {
#   name                = "rt-imported"
#   location            = "canadacentral"
#   resource_group_name = "rg-w1-spokes"
#
#   route {
#     name           = "blackhole-test"
#     address_prefix = "10.99.0.0/16"
#     next_hop_type  = "None"
#   }
# }

// Expected plan:  Plan: 1 to import, 0 to add, 0 to change, 0 to destroy.
// After apply the import block has done its job and can be deleted.


// ---------------------------------------------------------------------
// DRILL 2: rename without destroying (moved)
//
// Say you rename the label above from "rt-imported" to "spoke-rt".
// Without help Terraform thinks: old one gone -> DESTROY, new one -> CREATE.
// The moved block tells it: same resource, new name. Only state changes.
//
// Expected plan:  azurerm_route_table.rt-imported has moved to azurerm_route_table.spoke-rt
//                 Plan: 0 to add, 0 to change, 0 to destroy.
// ---------------------------------------------------------------------

# moved {
#   from = azurerm_route_table.rt-imported
#   to   = azurerm_route_table.spoke-rt
# }
