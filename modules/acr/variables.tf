variable "resource_group_name" {
  description = "Nom du groupe de ressources"
  type        = string
}

variable "location" {
  description = "Région Azure"
  type        = string
}

variable "acr_name" {
  description = "Nom du registre de conteneurs (doit être unique globalement, 5-50 caractères alphanumériques)"
  type        = string
}

variable "sku" {
  description = "SKU du registre (Basic, Standard, Premium)"
  type        = string
  default     = "Basic"
}