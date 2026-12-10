terraform {
  required_version = ">= 1.11"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # Estado remoto: permite que deploy y destroy (dos ejecuciones distintas)
  # compartan el mismo estado. use_lockfile evita ejecuciones simultáneas.
  # Backend parcial: bucket, región y llave se pasan en `terraform init`
  # desde las variables del repositorio. Así el código no apunta a ninguna cuenta.
  backend "s3" {
    encrypt      = true
    use_lockfile = true
  }
}

provider "aws" {
  region = var.region

  default_tags {
    tags = {
      Proyecto = "dojo-aws-demo"
      Curso    = "Cloud Computing, DevOps y DevOps Culture"
      Gestion  = "terraform"
    }
  }
}
