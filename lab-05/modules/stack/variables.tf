variable "env" {
  description = "Environment name, part of every container name"
  type        = string
}

variable "image" {
  description = "Application image, by digest"
  type        = string

  validation {
    condition     = can(regex("@sha256:[0-9a-f]{64}$", var.image))
    error_message = "Pass the image by digest (name@sha256:...), not by tag."
  }
}

variable "replicas" {
  description = "Application copies behind the proxy"
  type        = number
  default     = 2

  validation {
    condition     = var.replicas >= 2
    error_message = "At least two copies: /whoami must give two answers."
  }
}

variable "edge_network" {
  description = "Network created by the edge root"
  type        = string
}

variable "log_level" {
  description = "LOG_LEVEL of the application"
  type        = string
}

variable "cats_per_page" {
  description = "CATS_PER_PAGE of the application"
  type        = number
  default     = 3
}

variable "cat_greeting" {
  description = "CAT_GREETING, from the environment variable"
  type        = string
}

variable "db_password" {
  description = "DB_PASSWORD, from the environment secret"
  type        = string
  sensitive   = true

  validation {
    condition     = length(var.db_password) > 0
    error_message = "DB_PASSWORD is empty: set it as a secret of this GitHub Environment."
  }
}

variable "app_secret" {
  description = "APP_SECRET, from the environment secret"
  type        = string
  sensitive   = true

  validation {
    condition     = length(var.app_secret) > 0
    error_message = "APP_SECRET is empty: set it as a secret of this GitHub Environment."
  }
}
