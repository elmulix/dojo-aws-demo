terraform {
  required_version = ">= 1.11"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    archive = {
      source  = "hashicorp/archive"
      version = "~> 2.4"
    }
  }

  # Estado remoto en el mismo bucket del demo. La llave (key) se pasa en
  # `terraform init` para que cada PR tenga su propio estado:
  #   dojo-aws-demo/preview/pr-<número>.tfstate
  # Backend parcial: bucket, región y llave se pasan en `terraform init`
  # desde las variables del repositorio. Así el código no apunta a ninguna cuenta.
  backend "s3" {
    encrypt      = true
    use_lockfile = true
  }
}

provider "aws" {
  region = var.region

  # Las etiquetas de Lambda no admiten comas, por eso el curso va sin ellas.
  default_tags {
    tags = {
      Proyecto = "dojo-aws-demo"
      Curso    = "Cloud Computing DevOps y DevOps Culture"
      Gestion  = "terraform"
      Entorno  = "preview"
    }
  }
}
