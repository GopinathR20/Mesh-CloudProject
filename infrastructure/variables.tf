# variables.tf
variable "location" {
  description = "The Azure region to deploy resources into."
  type        = string
  default     = "Central India"
}
variable "microservices" {
  description = "List of microservice names."
  type        = list(string)
  default     = ["api-gateway", "admin-service", "classroom-service", "discovery-server", "user-service", "ai-service"]
}