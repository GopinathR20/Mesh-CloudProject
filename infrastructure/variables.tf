variable "location" {
  description = "The Azure region to deploy resources into."
  type        = string
  default     = "Central India"
}

variable "microservices" {
  description = "List of microservice names."
  type        = list(string)
  default     = ["api-gateway", "admin-service", "classroom-service", "discovery-server", "user-service", "ai-service-1"]
}

variable "build_id" {
  description = "The unique build ID for this deployment"
  type        = string
}
