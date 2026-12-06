variable "resource_group_name" {
  description = "Nom du groupe de ressources"
  type        = string
}

variable "location" {
  description = "Région Azure"
  type        = string
}

variable "environment_name" {
  description = "Nom de l'environnement Container Apps"
  type        = string
}

variable "app_name" {
  description = "Nom de l'application Container Apps"
  type        = string
}

variable "subnet_id" {
  description = "ID du subnet pour Container Apps"
  type        = string
}

variable "image_name" {
  description = "Image Docker à déployer"
  type        = string
}

variable "target_port" {
  description = "Port exposé par le conteneur"
  type        = number
  default     = 80
}

variable "acr_server" {
  description = "URL du serveur ACR"
  type        = string
}

variable "acr_username" {
  description = "Nom d'utilisateur ACR"
  type        = string
  sensitive   = true
}

variable "acr_password" {
  description = "Mot de passe ACR"
  type        = string
  sensitive   = true
}

variable "secrets" {
  description = "Secrets à injecter dans le conteneur"
  type        = map(string)
  default     = {}
  sensitive   = true
}

variable "env_vars" {
  description = "Variables d'environnement du conteneur"
  type        = map(string)
  default     = {}
}

variable "tags" {
  description = "Tags appliqués aux ressources"
  type        = map(string)
  default     = {}
}