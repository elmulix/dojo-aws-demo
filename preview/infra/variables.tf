variable "region" {
  description = "Región de AWS"
  type        = string
  default     = "us-east-1"
}

variable "pr_number" {
  description = "Número del pull request que origina el entorno"
  type        = string
}

variable "commit_sha" {
  description = "Commit desplegado"
  type        = string
  default     = "local"
}

variable "branch" {
  description = "Rama del pull request"
  type        = string
  default     = "local"
}

variable "deployed_at" {
  description = "Fecha y hora del despliegue (UTC)"
  type        = string
  default     = ""
}

variable "lambda_role_arn" {
  description = "Rol de ejecución de la Lambda (variable LAMBDA_ROLE_ARN del repositorio)"
  type        = string
}
