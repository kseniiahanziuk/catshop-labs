variable "docker_host" {
  description = "Docker engine address, set by the workflow as TF_VAR_docker_host"
  type        = string
}

variable "port" {
  description = "The one host port this space has"
  type        = number
}

variable "bind_ip" {
  description = "Host address the front door binds to"
  type        = string
  default     = "127.0.0.1"

  validation {
    condition     = var.bind_ip == "127.0.0.1"
    error_message = "The front door binds 127.0.0.1 only; Caddy is what faces the internet."
  }
}

variable "public_url" {
  description = "Public URL of this space, set by the workflow as TF_VAR_public_url"
  type        = string
  default     = ""
}

variable "edge_network" {
  description = "Shared network the environments' proxies join"
  type        = string
  default     = "lab05-edge"
}

variable "envs" {
  description = "Environments the front door routes to"
  type        = list(string)
  default     = ["integration", "prod"]
}
