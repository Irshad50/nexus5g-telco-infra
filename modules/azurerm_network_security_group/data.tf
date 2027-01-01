data "azurerm_resource_group" "rg" {
  for_each = var.nsgs

  name = each.value.resource_group_name
}
