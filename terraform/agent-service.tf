# =============================================================================
# SERVICE: AI AGENT (LangChain)
# =============================================================================

resource "aws_ecs_task_definition" "agent" {
  family                   = "${var.project_name}-agent-task"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = var.agent_cpu
  memory                   = var.agent_memory
  execution_role_arn       = aws_iam_role.ecs_execution_role.arn

  container_definitions = jsonencode([
    {
      name      = "agent"
      image     = var.agent_image
      cpu       = var.agent_cpu
      memory    = var.agent_memory
      essential = true
      portMappings = [
        {
          containerPort = 80
          hostPort      = 80
          protocol      = "tcp"
        }
      ]
      environment = [
        {
          name  = "VECTOR_DB_HOST"
          value = "vectordb.internal.local"
        },
        {
          name  = "VECTOR_DB_PORT"
          value = "8000"
        }
      ]
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = aws_cloudwatch_log_group.logs.name
          "awslogs-region"        = var.aws_region
          "awslogs-stream-prefix" = "agent"
        }
      }
    }
  ])

  tags = {
    Name = "${var.project_name}-agent-task"
  }
}

resource "aws_ecs_service" "agent" {
  name            = "${var.project_name}-agent-service"
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.agent.arn
  desired_count   = var.agent_desired_count
  launch_type     = "FARGATE"

  network_configuration {
    subnets          = aws_subnet.private[*].id
    security_groups  = [aws_security_group.ecs_sg.id]
    assign_public_ip = false
  }

  load_balancer {
    target_group_arn = aws_lb_target_group.agent_tg.arn
    container_name   = "agent"
    container_port   = 80
  }

  depends_on = [aws_lb_listener.front_end]

  tags = {
    Name = "${var.project_name}-agent-service"
  }
}
