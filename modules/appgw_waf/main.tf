# ==============================================================
# PUBLIC IP FOR APPLICATION GATEWAY
# ==============================================================
resource "azurerm_public_ip" "appgw_pip" {
  name                = "${var.project_name}-appgw-pip"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
}

# ==============================================================
# APPLICATION GATEWAY (WAF_v2)
# ==============================================================
resource "azurerm_application_gateway" "appgw" {
  name                = "${var.project_name}-appgw"
  location            = var.location
  resource_group_name = var.resource_group_name

  # ---- SKU ----
  sku {
    name     = "WAF_v2"
    tier     = "WAF_v2"
    capacity = 1
  }

  ssl_policy {
    policy_type = "Predefined"
    policy_name = "AppGwSslPolicy20170401S"
  }

  # ---- Gateway IP Config ----
  gateway_ip_configuration {
    name      = "gwipcfg"
    subnet_id = var.appgw_subnet_id
  }

  # ---- Frontend Port ----
  frontend_port {
    name = "http-port"
    port = 80
  }

  # ---- Frontend IP ----
  frontend_ip_configuration {
    name                 = "frontend-public"
    public_ip_address_id = azurerm_public_ip.appgw_pip.id
  }

  # ---- Backend Pools ----
  backend_address_pool {
    name         = "pool-fitness"
    ip_addresses = [var.fitness_private_ip]
  }

  backend_address_pool {
    name         = "pool-organic"
    ip_addresses = [var.organic_private_ip]
  }

  # ---- Backend HTTP Settings ----
  backend_http_settings {
    name                  = "http-settings-fitness"
    protocol              = "Http"
    port                  = 80
    request_timeout       = 20
    cookie_based_affinity = "Disabled"
  }

  backend_http_settings {
    name                  = "http-settings-organic"
    protocol              = "Http"
    port                  = 80
    request_timeout       = 20
    cookie_based_affinity = "Disabled"
  }

  # ---- HTTP Listeners (host-based) ----
  http_listener {
    name                           = "listener-fitness"
    frontend_ip_configuration_name = "frontend-public"
    frontend_port_name             = "http-port"
    protocol                       = "Http"
    host_name                      = var.fitness_host
  }

  http_listener {
    name                           = "listener-organic"
    frontend_ip_configuration_name = "frontend-public"
    frontend_port_name             = "http-port"
    protocol                       = "Http"
    host_name                      = var.organic_host
  }

  # ---- Routing Rules ----
  request_routing_rule {
    name                       = "rule-fitness"
    rule_type                  = "Basic"
    priority                   = 100
    http_listener_name         = "listener-fitness"
    backend_address_pool_name  = "pool-fitness"
    backend_http_settings_name = "http-settings-fitness"
  }

  request_routing_rule {
    name                       = "rule-organic"
    rule_type                  = "Basic"
    priority                   = 200
    http_listener_name         = "listener-organic"
    backend_address_pool_name  = "pool-organic"
    backend_http_settings_name = "http-settings-organic"
  }

  # ---- WAF Policy Association ----
  firewall_policy_id = azurerm_web_application_firewall_policy.waf_policy.id
}

# ==============================================================
# WEB APPLICATION FIREWALL POLICY (WAF Policy)
# ==============================================================
resource "azurerm_web_application_firewall_policy" "waf_policy" {
  name                = "${var.project_name}-waf-policy"
  resource_group_name = var.resource_group_name
  location            = var.location

  policy_settings {
    enabled                     = true
    mode                        = "Prevention"
    request_body_check          = true
    file_upload_limit_in_mb     = 100
    max_request_body_size_in_kb = 128
  }

  managed_rules {
    managed_rule_set {
      type    = var.waf_rule_set_type
      version = var.waf_rule_set_version
    }
  }
}