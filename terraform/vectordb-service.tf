# =============================================================================
# SERVICE: VECTOR DATABASE (ChromaDB/Qdrant)
# =============================================================================

resource "aws_ecs_task_definition" "vectordb" {
  family                   = "${var.project_name}-vectordb-task"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = var.vectordb_cpu
  memory                   = var.vectordb_memory
  execution_role_arn       = aws_iam_role.ecs_execution_role.arn

  volume {
    name = "efs-storage"
    efs_volume_configuration {
      file_system_id = aws_efs_file_system.vector_store.id
      root_directory = "/"
    }
  }

  container_definitions = jsonencode([
    {
      name      = "vectordb"
      image     = var.vectordb_image
      cpu       = var.vectordb_cpu
      memory    = var.vectordb_memory
      essential = true
      portMappings = [
        {
          containerPort = 8000
          hostPort      = 8000
          protocol      = "tcp"
        }
      ]
      mountPoints = [
        {
          sourceVolume  = "efs-storage"
          containerPath = "/chroma/chroma"
          readOnly      = false
        }
      ]
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = aws_cloudwatch_log_group.logs.name
          "awslogs-region"        = var.aws_region
          "awslogs-stream-prefix" = "vectordb"
        }
      }
    }
  ])

  tags = {
    Name = "${var.project_name}-vectordb-task"
  }
}

resource "aws_service_discovery_service" "vectordb" {
  name = "vectordb"

  dns_config {
    namespace_id = aws_service_discovery_private_dns_namespace.main.id
    dns_records {
      ttl  = 10
      type = "A"
    }
    routing_policy = "MULTIVALUE"
  }

  health_check_custom_config {
    failure_threshold = 1
  }

  tags = {
    Name = "${var.project_name}-vectordb-discovery"
  }
}

resource "aws_ecs_service" "vectordb" {
  name            = "${var.project_name}-vectordb-service"
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.vectordb.arn
  desired_count   = 1
  launch_type     = "FARGATE"

  network_configuration {
    subnets          = aws_subnet.private[*].id
    security_groups  = [aws_security_group.ecs_sg.id]
    assign_public_ip = false
  }

  service_registries {
    registry_arn = aws_service_discovery_service.vectordb.arn
  }

  tags = {
    Name = "${var.project_name}-vectordb-service"
  }
}
