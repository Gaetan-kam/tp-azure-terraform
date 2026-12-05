variable "resource_group_name" {
  type        = string
  description = "Nom du resource group"
}

variable "location" {
  type        = string
  description = "Région Azure"
}

variable "environment_name" {
  type        = string
  description = "Nom de l'environnement Container Apps"
}

variable "app_name" {
  type        = string
  description = "Nom de l'application Container Apps"
}

variable "subnet_id" {
  type        = string
  description = "ID du subnet pour l'environnement Container Apps"
}

variable "image_name" {
  type        = string
  description = "Nom de l'image Docker à déployer"
}

variable "target_port" {
  type        = number
  description = "Port cible de l'application"
  default     = 3000
}

variable "env_vars" {
  type        = map(string)
  description = "Variables d'environnement classiques"
  default     = {}
}

variable "secrets" {
  type        = map(string)
  description = "Secrets à injecter dans l'application"
  sensitive   = true
  default     = {}
}

variable "tags" {
  type        = map(string)
  description = "Tags à appliquer aux ressources"
  default     = {}
}