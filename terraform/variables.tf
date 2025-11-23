variable "aws_region" {
  description = "AWS region to deploy resources"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Project name used for resource naming"
  type        = string
  default     = "ai-agent"
}

variable "vpc_cidr" {
  description = "CIDR block for VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "vectordb_cpu" {
  description = "CPU units for vector database task"
  type        = number
  default     = 1024
}

variable "vectordb_memory" {
  description = "Memory (MB) for vector database task"
  type        = number
  default     = 2048
}

variable "agent_cpu" {
  description = "CPU units for agent task"
  type        = number
  default     = 1024
}

variable "agent_memory" {
  description = "Memory (MB) for agent task"
  type        = number
  default     = 2048
}

variable "agent_desired_count" {
  description = "Desired number of agent tasks"
  type        = number
  default     = 2
}

variable "agent_image" {
  description = "Docker image for agent service"
  type        = string
  default     = "your-account-id.dkr.ecr.us-east-1.amazonaws.com/agent-repo:latest"
}

variable "vectordb_image" {
  description = "Docker image for vector database"
  type        = string
  default     = "chromadb/chroma:latest"
}
