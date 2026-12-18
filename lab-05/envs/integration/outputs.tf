output "url" {
  description = "Where this environment answers"
  value       = var.public_url != "" ? "${trimsuffix(var.public_url, "/")}/integration" : "/integration"
}

output "proxy" {
  description = "What the edge routes to"
  value       = module.stack.proxy
}

output "copies" {
  description = "Application copies behind the proxy"
  value       = module.stack.copies
}

output "config" {
  description = "The hash /ready will report, known at plan time"
  value       = module.stack.config
}
