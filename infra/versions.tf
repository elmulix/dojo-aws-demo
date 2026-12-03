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
  backend "s3" {
    bucket       = "dojo-aws-demo-tfstate-842718155995"
    key          = "dojo-aws-demo/terraform.tfstate"
    region       = "us-east-1"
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
