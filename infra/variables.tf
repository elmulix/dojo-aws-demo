variable "region" {
  description = "Región de AWS"
  type        = string
  default     = "us-east-1"
}

variable "instance_type" {
  description = "Tipo de instancia EC2 (t3.micro corre sobre el hipervisor Nitro)"
  type        = string
  default     = "t3.micro"
}

variable "reto" {
  description = "Etiqueta del hiper-sprint o reto del Dojo"
  type        = string
  default     = "S6"
}
