# Set by the workflow as TF_VAR_docker_host. No default on purpose: a default
# that only works on one laptop is a default that breaks in CI.
variable "docker_host" {
  description = "Docker engine address, e.g. ssh://user@host or unix:///var/run/docker.sock"
  type        = string
}

# The one published port the roster gives this space (TF_VAR_port).
variable "port" {
  description = "Host port the proxy publishes"
  type        = number

  validation {
    condition     = var.port > 0 && var.port < 65536
    error_message = "port must be between 1 and 65535."
  }
}

# The address the proxy binds to on the host (TF_VAR_bind_ip).
variable "bind_ip" {
  description = "Host address the proxy port is bound to"
  type        = string
  default     = "127.0.0.1"
}

variable "web_count" {
  description = "How many copies of the web server run behind the proxy"
  type        = number
  default     = 2

  validation {
    condition     = var.web_count >= 1
    error_message = "web_count must be at least 1."
  }
}

# Set by the course pipeline as TF_VAR_public_url. Empty when run without it,
# and then the url output falls back to the local bind address.
variable "public_url" {
  description = "Public URL of this space, if known"
  type        = string
  default     = ""
}
