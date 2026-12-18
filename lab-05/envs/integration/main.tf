terraform {
  required_version = ">= 1.6.0, < 2.0.0"

  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "3.9.0"
    }
  }
}

provider "docker" {
  host = var.docker_host

  # GHCR packages are private by default; the workflow passes its own token
  registry_auth {
    address  = "ghcr.io"
    username = var.registry_user
    password = var.registry_token
  }
}

module "stack" {
  source = "../../modules/stack"

  env          = "integration"
  image        = var.image
  edge_network = var.edge_network
  log_level    = "debug"
  cat_greeting = var.cat_greeting
  db_password  = var.db_password
  app_secret   = var.app_secret
}

# The old image resource deleted the image on replace; forget it, keep the image
removed {
  from = module.stack.docker_image.app

  lifecycle {
    destroy = false
  }
}
