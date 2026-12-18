output "proxy" {
  description = "What the edge routes to"
  value       = docker_container.proxy.name
}

output "copies" {
  description = "Application copies behind the proxy"
  value       = docker_container.app[*].name
}

output "network" {
  description = "This environment's own network"
  value       = docker_network.env.name
}

# Same material, same order and same truncation as config_hash() in app.py
output "config" {
  description = "The hash /ready will report, known at plan time"
  value = nonsensitive(substr(sha256(jsonencode({
    app_secret    = var.app_secret == "" ? "unset" : substr(sha256(var.app_secret), 0, 12)
    cat_greeting  = var.cat_greeting
    cats_per_page = var.cats_per_page
    database      = substr(sha256(local.database_url), 0, 12)
    log_level     = var.log_level
  })), 0, 16))
}
