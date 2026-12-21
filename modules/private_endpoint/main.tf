resource "azurerm_private_dns_zone" "private_dns_zone" {
  name                = "privatelink.postgres.database.azure.com"
  resource_group_name = var.resource_group_name

}

resource "azurerm_private_dns_zone_virtual_network_link" "private_dns_zone_link" {
  name                = "private-dns-zone-link"
  private_dns_zone_id = azurerm_private_dns_zone.private_dns_zone.id
  virtual_network_id  = var.vnet_id

  depends_on = [var.subnet_prefixes]
}


// create private endpoint for container registry

resource "azurerm_private_endpoint" "container_registry" {
  name                = "${var.resource_group_name}-acr-pe"
  location            = var.location
  resource_group_name = var.resource_group_name
  subnet_id           = var.subnet_ids["app"]

  private_service_connection {
    name                           = "${var.resource_group_name}-acr-psc"
    private_connection_resource_id = var.acr_id
    subresource_names              = ["registry"]
    is_manual_connection           = false
  }


  private_dns_zone_group {
    name                 = "${var.resource_group_name}-acr-dnszonegroup"
    private_dns_zone_ids = [azurerm_private_dns_zone.acr_dns_zone.id]
  }

}

resource "azurerm_private_dns_zone" "acr_dns_zone" {
  name                = "privatelink.azurecr.io"
  resource_group_name = var.resource_group_name

}

resource "azurerm_private_dns_zone_virtual_network_link" "acr_dns_zone_link" {
  name                = "${var.resource_group_name}-acr-dnszone-link"
  private_dns_zone_id = azurerm_private_dns_zone.acr_dns_zone.id
  virtual_network_id  = var.vnet_id

  depends_on = [var.subnet_prefixes]
}

