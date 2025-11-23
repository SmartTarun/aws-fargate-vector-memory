# =============================================================================
# ECS CLUSTER & SERVICE DISCOVERY
# =============================================================================

resource "aws_ecs_cluster" "main" {
  name = "${var.project_name}-cluster"
  tags = {
    Name = "${var.project_name}-cluster"
  }
}

resource "aws_cloudwatch_log_group" "logs" {
  name              = "/ecs/${var.project_name}"
  retention_in_days = 7
  tags = {
    Name = "${var.project_name}-logs"
  }
}

resource "aws_service_discovery_private_dns_namespace" "main" {
  name        = "internal.local"
  description = "Service discovery namespace for vector database"
  vpc         = aws_vpc.main.id
  tags = {
    Name = "${var.project_name}-service-discovery"
  }
}
