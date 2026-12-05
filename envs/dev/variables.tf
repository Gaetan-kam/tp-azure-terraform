variable "location" {
  type        = string
  description = "Région Azure"
  default     = "francecentral"
}

variable "storage_account_name" {
  type        = string
  description = "Nom du storage account (doit être unique, 3-24 chars, minuscules/chiffres)"
  default     = "tfstatenouvelagent2026"   
}

variable "tags" {
  type        = map(string)
  description = "Tags globaux"
  default = {
    Environment = "dev"
    Project     = "Teolia"
    ManagedBy   = "Terraform"
  }
}

variable "api_image" {
  description = "Image Docker de l'API à déployer"
  type        = string
  default     = "mcr.microsoft.com/azuredocs/containerapps-helloworld:latest"
}
