variable "project_id" {
  description = "GCP Project ID"
  type        = string
}

variable "region" {
  description = "GCP Region"
  type        = string
}

variable "zone" {
  description = "GCP Zone"
  type        = string
}

variable "instance_name" {
  description = "VM Instance Name"
  type        = string
}

variable "vm_type" {
  description = "Type of VM instance"
  type        = string
}

variable "guest_accelerator_type" {
  description = "Type of GPU to attach"
  type        = string
}

variable "image" {
  description = "Image type for the boot disk"
  type        = string
}

variable "disk_size" {
  description = "Size of the boot disk in GB"
  type        = number
}

variable "disk_type" {
  description = "Type of the boot disk"
  type        = string
}

variable "facefusion_port" {
  description = "Port for FaceFusion Web UI"
  type        = string
  default     = "7860"
}

variable "telegram_bot_token" {
  type        = string
  description = "Telegram Bot Token"
  default     = ""
}

variable "telegram_chat_id" {
  type        = string
  description = "Telegram Chat ID"
  default     = ""
}