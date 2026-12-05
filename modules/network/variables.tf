variable "resource_group_name" {
  type        = string
  description = "Nom du resource group"
}

variable "location" {
  type        = string
  description = "Région Azure"
  default     = "francecentral"
}

variable "vnet_name" {
  type        = string
  description = "Nom du VNet"
  default     = "vnet-teolia"
}

variable "vnet_cidr" {
  type        = list(string)
  description = "CIDR du VNet"
  default     = ["10.0.0.0/16"]
}

variable "subnet_cidrs" {
  type        = map(string)
  description = "Map des CIDR pour chaque subnet"
  default = {
    "container_apps" = "10.0.1.0/23"
    "database"       = "10.0.3.0/24"
  }
}

variable "tags" {
  type        = map(string)
  description = "Tags à appliquer aux ressources"
  default     = {}
}