terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

provider "docker" {}

resource "docker_network" "ssed_network" {
  name   = "ssed-terraform-network"
  driver = "bridge"
}

resource "docker_image" "nginx" {
  name         = "nginx:alpine"
  keep_locally = true
}

resource "docker_container" "ssed_container" {
  name  = "ssed-terraform-container"
  image = docker_image.nginx.image_id

  ports {
    internal = 80
    external = 8082
  }

  networks_advanced {
    name = docker_network.ssed_network.name
  }

  labels {
    label = "environment"
    value = "production"
  }

  labels {
    label = "project"
    value = "ssed"
  }
}

output "application_url" {
  value = "http://localhost:8082"
}