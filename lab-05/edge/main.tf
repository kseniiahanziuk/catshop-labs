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
}

resource "docker_image" "nginx" {
  name         = "nginx:1.27-alpine"
  keep_locally = true
}

resource "docker_network" "edge" {
  name = var.edge_network
}

resource "docker_container" "edge" {
  name    = "edge"
  image   = docker_image.nginx.image_id
  restart = "unless-stopped"

  upload {
    file = "/etc/nginx/nginx.conf"
    content = templatefile("${path.module}/nginx.conf.tftpl", {
      envs = var.envs
    })
  }

  ports {
    internal = 80
    external = var.port
    ip       = var.bind_ip
  }

  networks_advanced {
    name = docker_network.edge.name
  }
}
