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
