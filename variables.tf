variable "resource_group_name" {
  type        = string
  description = "Основа за името на групата ресурси"
}

variable "location" {
  type        = string
  description = "Регион, в който се създават ресурсите"
  default     = "Spain Central"
}

variable "app_service_plan_name" {
  type        = string
  description = "Основа за името на плана на App Service"
}

variable "app_service_name" {
  type        = string
  description = "Основа за името на уеб приложението"
}

variable "github_repo_url" {
  type        = string
  description = "Адрес на хранилището, от което се разгръща кодът"
}

variable "github_branch" {
  type        = string
  description = "Клон, от който се разгръща"
  default     = "master"
}

variable "node_version" {
  type        = string
  description = "Версия на Node.js за приложението"
  default     = "22-lts"
}
