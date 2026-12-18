terraform {
  required_providers {
    docker = {
      source = "kreuzwerker/docker"
    }
  }
}

locals {
  database_url = "postgresql://catshop:${urlencode(var.db_password)}@${docker_container.db.name}:5432/catshop"
}

resource "docker_image" "postgres" {
  name         = "postgres:16-alpine"
  keep_locally = true
}

resource "docker_image" "nginx" {
  name         = "nginx:1.27-alpine"
  keep_locally = true
}

# Both environments share one engine: an old digest can still be running in the
# other environment, so Terraform must never delete it
resource "docker_image" "release" {
  name         = var.image
  keep_locally = true
}

resource "docker_network" "env" {
  name = "lab05-${var.env}"
}

resource "docker_volume" "pgdata" {
  name = "lab05-${var.env}-pgdata"
}

resource "docker_container" "db" {
  name    = "db-${var.env}"
  image   = docker_image.postgres.image_id
  restart = "unless-stopped"

  env = [
    "POSTGRES_USER=catshop",
    "POSTGRES_DB=catshop",
    "POSTGRES_PASSWORD=${var.db_password}",
  ]

  volumes {
    volume_name    = docker_volume.pgdata.name
    container_path = "/var/lib/postgresql/data"
  }

  networks_advanced {
    name = docker_network.env.name
  }
}

resource "docker_container" "app" {
  count = var.replicas

  name     = "app-${var.env}-${count.index}"
  hostname = "app-${var.env}-${count.index}"
  image    = docker_image.release.image_id
  restart  = "unless-stopped"

  env = [
    "APP_ENV=${var.env}",
    "INSTANCE_ID=${var.env}-${count.index}",
    "LOG_LEVEL=${var.log_level}",
    "CAT_GREETING=${var.cat_greeting}",
    "CATS_PER_PAGE=${var.cats_per_page}",
    "APP_SECRET=${var.app_secret}",
    "DATABASE_URL=${local.database_url}",
    "IMAGE_DIGEST=${split("@", var.image)[1]}",
  ]

  networks_advanced {
    name = docker_network.env.name
  }
}

resource "docker_container" "proxy" {
  name    = "proxy-${var.env}"
  image   = docker_image.nginx.image_id
  restart = "unless-stopped"

  upload {
    file = "/etc/nginx/nginx.conf"
    content = templatefile("${path.module}/nginx.conf.tftpl", {
      upstreams = docker_container.app[*].name
    })
  }

  # Only the proxy is on both networks, so the edge never sees the database
  networks_advanced {
    name = docker_network.env.name
  }

  networks_advanced {
    name = var.edge_network
  }
}
