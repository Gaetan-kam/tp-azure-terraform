variable "resource_group_name" {
  type        = string
  description = "Nom du resource group"
}

variable "location" {
  type        = string
  description = "Région Azure"
  default     = "francecentral"
}

variable "cosmos_db_name" {
  type        = string
  description = "Nom du compte Cosmos DB"
  default     = "cosmos-teolia"
}

variable "subnet_id" {
  type        = string
  description = "ID du subnet pour le Private Endpoint"
}

variable "vnet_id" {
  description = "ID du VNet pour lier la Private DNS Zone"
  type        = string
}

variable "tags" {
  type        = map(string)
  description = "Tags à appliquer aux ressources"
  default     = {}
}