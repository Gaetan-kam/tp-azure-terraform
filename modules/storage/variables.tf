variable "resource_group_name" {
  type        = string
  description = "Nom du resource group où créer le storage account"
}

variable "location" {
  type        = string
  description = "Région Azure"
  default     = "francecentral"
}

variable "storage_account_name" {
  type        = string
  description = "Nom du storage account (doit être unique globalement, 3-24 caractères, minuscules et chiffres uniquement)"
  
  validation {
    condition     = can(regex("^[a-z0-9]{3,24}$", var.storage_account_name))
    error_message = "Le nom du storage account doit contenir 3-24 caractères, uniquement des minuscules et des chiffres."
  }
}

variable "container_name" {
  type        = string
  description = "Nom du container blob"
  default     = "frontend"
}

variable "tags" {
  type        = map(string)
  description = "Tags à appliquer aux ressources"
  default     = {}
}