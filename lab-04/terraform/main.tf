terraform {
  required_version = ">= 1.6.0, < 2.0.0"

  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "3.9.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.7"
    }
  }
}

provider "docker" {
  host = var.docker_host
}

# --- images -----------------------------------------------------------------

resource "docker_image" "postgres" {
  name         = "postgres:16-alpine"
  keep_locally = true
}

resource "docker_image" "nginx" {
  name         = "nginx:1.27-alpine"
  keep_locally = true
}

# --- network and storage ----------------------------------------------------

resource "docker_network" "lab04" {
  name = "lab04-net"
}

resource "docker_volume" "pgdata" {
  name = "lab04-pgdata"
}

# --- database ---------------------------------------------------------------

resource "random_password" "db" {
  length  = 32
  special = false
}

resource "docker_container" "db" {
  name    = "db"
  image   = docker_image.postgres.image_id
  restart = "unless-stopped"

  env = [
    "POSTGRES_USER=catshop",
    "POSTGRES_DB=catshop",
    "POSTGRES_PASSWORD=${random_password.db.result}",
  ]

  volumes {
    volume_name    = docker_volume.pgdata.name
    container_path = "/var/lib/postgresql/data"
  }

  networks_advanced {
    name = docker_network.lab04.name
  }

  # No ports block: the database is reachable only by name ("db") from
  # containers on lab04-net, never from the host or the internet.
}

# --- web copies -------------------------------------------------------------

resource "docker_container" "web" {
  count = var.web_count

  name     = "web-${count.index}"
  hostname = "web-${count.index}"
  image    = docker_image.nginx.image_id
  restart  = "unless-stopped"

  # The whole nginx.conf, not just conf.d/default.conf: the image's own
  # nginx.conf starts one worker per host CPU, which a shared box with half a
  # core and a 512-process limit does not need.
  upload {
    file    = "/etc/nginx/nginx.conf"
    content = file("${path.module}/web.conf")
  }

  networks_advanced {
    name = docker_network.lab04.name
  }
}

# --- proxy ------------------------------------------------------------------

resource "docker_container" "proxy" {
  name    = "proxy"
  image   = docker_image.nginx.image_id
  restart = "unless-stopped"

  upload {
    file = "/etc/nginx/nginx.conf"
    content = templatefile("${path.module}/nginx.conf.tftpl", {
      upstreams = docker_container.web[*].name
      web_port  = 80
    })
  }

  ports {
    internal = 80
    external = var.port
    ip       = var.bind_ip
  }

  networks_advanced {
    name = docker_network.lab04.name
  }
}
