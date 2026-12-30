resource "azurerm_resource_group" "dns_zone" {
  name     = "rg-azure-dns"
  location = "Sweden Central"
}

resource "azurerm_dns_zone" "schillman" {
  name                = var.dns_zone_name
  resource_group_name = azurerm_resource_group.dns_zone.name
}

resource "azurerm_dns_a_record" "www" {
  name                = "*"
  zone_name           = azurerm_dns_zone.schillman.name
  resource_group_name = azurerm_resource_group.dns_zone.name
  ttl                 = 3600

  records = ["140.82.121.4"]
}

resource "azurerm_dns_txt_record" "spf" {
  name                = "@"
  zone_name           = azurerm_dns_zone.schillman.name
  resource_group_name = azurerm_resource_group.dns_zone.name
  ttl                 = 3600

  record {
    value = "v=spf1 include:spf.protection.outlook.com -all"
  }
}

resource "azurerm_dns_txt_record" "_dmarc" {
  name                = "_dmarc"
  zone_name           = azurerm_dns_zone.schillman.name
  resource_group_name = azurerm_resource_group.dns_zone.name
  ttl                 = 3600

  record {
    value = "v=DMARC1; p=quarantine; pct=100"
  }

  # Proof for another service that the domain is ours. Mail servers only read the line above.
  record {
    value = "subdomain-owner-verification"
  }
  record {
    value = "6edd77676f513697e5248eb829667b86"
  }
}

resource "azurerm_dns_mx_record" "mx" {
  name                = "@"
  zone_name           = azurerm_dns_zone.schillman.name
  resource_group_name = azurerm_resource_group.dns_zone.name
  ttl                 = 3600

  record {
    preference = 1
    exchange   = var.mx_record
  }
}

resource "azurerm_dns_cname_record" "autodiscover" {
  name                = "autodiscover"
  zone_name           = azurerm_dns_zone.schillman.name
  resource_group_name = azurerm_resource_group.dns_zone.name
  ttl                 = 3600
  record              = "autodiscover.outlook.com."
}

resource "azurerm_dns_cname_record" "enterpriseenrollment" {
  name                = "enterpriseenrollment"
  zone_name           = azurerm_dns_zone.schillman.name
  resource_group_name = azurerm_resource_group.dns_zone.name
  ttl                 = 3600
  record              = "enterpriseenrollment.manage.microsoft.com"
}

resource "azurerm_dns_cname_record" "enterpriseregistration" {
  name                = "enterpriseregistration"
  zone_name           = azurerm_dns_zone.schillman.name
  resource_group_name = azurerm_resource_group.dns_zone.name
  ttl                 = 3600
  record              = "enterpriseregistration.windows.net."
}

resource "azurerm_dns_cname_record" "dkim_selector" {
  for_each            = var.dns_cname_record
  name                = each.key
  zone_name           = azurerm_dns_zone.schillman.name
  resource_group_name = azurerm_resource_group.dns_zone.name
  ttl                 = 3600
  record              = each.value.record
}

# The address of the MCP server. A record with its own name wins over the wildcard above.
resource "azurerm_dns_cname_record" "mcp" {
  name                = "mcp"
  zone_name           = azurerm_dns_zone.schillman.name
  resource_group_name = azurerm_resource_group.dns_zone.name
  ttl                 = 3600
  record              = "cloudvend-mcp.yellowforest-159ae918.swedencentral.azurecontainerapps.io"
}

# Proves to Azure that the domain belongs to whoever binds it to the app.
resource "azurerm_dns_txt_record" "asuid_mcp" {
  name                = "asuid.mcp"
  zone_name           = azurerm_dns_zone.schillman.name
  resource_group_name = azurerm_resource_group.dns_zone.name
  ttl                 = 3600

  record {
    value = "E87CD7393CB2569E660849D8E8131FF062A0E313DB38807692D1FA480D153F68"
  }
}
