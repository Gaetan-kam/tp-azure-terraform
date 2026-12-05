variable "location" {
  type        = string
  description = "Région Azure"
  default     = "francecentral"
}

variable "storage_account_name" {
  type        = string
  description = "Nom du storage account (doit être unique, 3-24 chars, minuscules/chiffres)"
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