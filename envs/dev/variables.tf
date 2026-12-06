variable "location" {
  type    = string
  default = "francecentral"
}

variable "tags" {
  type = map(string)
  default = {
    Project     = "Teolia"
    Environment = "dev"
    ManagedBy   = "Terraform"
  }
}

variable "api_image" {
  type = string
  # default = "mcr.microsoft.com/azuredocs/containerapps-helloworld:latest"
}

variable "acr_password" {
  description = "Mot de passe admin de l'ACR (injecté par le pipeline)"
  type        = string
  sensitive   = true
}
