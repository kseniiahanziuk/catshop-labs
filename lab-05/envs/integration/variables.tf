variable "docker_host" {
  description = "Docker engine address, set by the workflow as TF_VAR_docker_host"
  type        = string
}

variable "public_url" {
  description = "Public URL of this space, set by the workflow as TF_VAR_public_url"
  type        = string
  default     = ""
}

variable "image" {
  description = "Application image by digest, from the workflow"
  type        = string
}

variable "edge_network" {
  description = "Network created by the edge root"
  type        = string
  default     = "lab05-edge"
}

variable "cat_greeting" {
  description = "CAT_GREETING, environment variable of this GitHub Environment"
  type        = string
}

variable "db_password" {
  description = "DB_PASSWORD, environment secret of this GitHub Environment"
  type        = string
  sensitive   = true
}

variable "app_secret" {
  description = "APP_SECRET, environment secret of this GitHub Environment"
  type        = string
  sensitive   = true
}

variable "registry_user" {
  description = "GHCR user the engine pulls the image as"
  type        = string
}

variable "registry_token" {
  description = "GHCR token the engine pulls the image with"
  type        = string
  sensitive   = true
}
