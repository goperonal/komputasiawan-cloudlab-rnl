variable "resource_group_name" {
  type        = string
  description = "Nama Resource Group di Azure"
  default     = "rg-cloud-apps"
}

variable "location" {
  type        = string
  description = "Region Azure untuk deployment"
  default     = "southeastasia"
}

variable "admin_username" {
  type        = string
  description = "Username administrator untuk Linux VM"
  default     = "azureuser"
}

variable "ssh_public_key" {
  type        = string
  description = "Isi SSH Public Key atau path ke file .pub"
  default     = ""
}

variable "vm_size" {
  type        = string
  description = "Ukuran VM Azure (Disarankan minimal Standard_B2s untuk Moodle & WordPress)"
  default     = "Standard_B2s"
}
