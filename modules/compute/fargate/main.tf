
data "aws_ecr_repository" "this" {
  name = "${var.ecr_repo}"
}

data "aws_caller_identity" "current" {}

data "aws_alb" "this" {
  arn = var.alb_arn
}

locals {
  tgname = "tg-${var.appname}"
  tgport = var.app_port
}

/* CloudWatch Log group fargate application */
resource "aws_cloudwatch_log_group" "this" {
  name              = "/ecs/${var.ecr_repo}/${var.appname}"
  retention_in_days = 14
}

/* ECS IAM Role Trust Policies  */

data "aws_iam_policy_document" "ecs_task_trust" {
  statement {
    sid     = "AllowAssumeRoleEcsTask"
    effect  = "Allow"
    actions = ["sts:AssumeRole"]
    
    principals {
      type = "Service"
      identifiers = ["ecs-tasks.amazonaws.com"]
    }
  }
}

data "aws_iam_policy_document" "ecs_execution_trust" {
  statement {
    sid = "AllowAssumeRoleEcsExecution"
    effect = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ecs-tasks.amazonaws.com"]
    }
  }
}

/* Create ecs-execution Role Permissions */

data "aws_iam_policy_document" "ecs_execution_permissions" {
  statement {  
    sid     = "ECRGetAuthToken"
    effect  = "Allow"
    actions = ["ecr:GetAuthorizationToken"]
    resources = ["*"]
  }

  statement {
    sid    = "ECRPullImage"
    effect = "Allow"
    actions = [
      "ecr:BatchCheckLayerAvailability",
      "ecr:GetDownloadUrlForLayer",
      "ecr:BatchGetImage",
    ]
    resources = [data.ecr_repository.this.arn]
  }

  statement {
    sid    = "CloudWatchLogs"
    effect = "Allow"
    actions = [
      "logs:CreateLogStream",
      "logs:PutLogEvents",
      "logs:CreateLogGroup",
      "logs:DescribeLogStreams",
      "logs:DescribeLogGroups",
    ]
    resources = ["arn:aws:logs:${var.aws_region}:${data.aws_caller_identity.current.account_id}:log-group:/ecs/${ecr_repo}/${appname}:*",
                 "arn:aws:logs:${var.aws_region}:${data.aws_caller_identity.current.account_id}:log-group:/ecs/${ecr_repo}/${appname}:log-stream:*"]
  }
}

/* ecs-task permissions */

data "aws_iam_policy_document" "ecs_task_permissions" {
  statement {  
    sid     = "EC2Permissions"
    effect  = "Allow"
    actions = ["ec2:describeVpcs", "ec2:describeSubnets", "ec2:describeSecurityGroups", "ssmmessages:CreateControlChannel", "ssmmessages:CreateDataChannel", "ssmmessages:OpenControlChannel", "ssmmessages:OpenDataChannel"]
    resources = ["*"]
  }
}

# --- IAM Roles and Policy Attachments --- #

# IAM roles for ECS tasks and execution
resource "aws_iam_role" "ecs_exec" {
  name = "${var.appname}-execution-role"
  assume_role_policy = data.aws_iam_policy_document.ecs_execution_trust.json
}

resource "aws_iam_role_policy_attachment" "ecs_exec_managed_policy" {
  role       = aws_iam_role.ecs_exec.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

/*
resource "aws_iam_role_policy" "ecs_execution_policy" {
  name   = "${var.appname}-execution-policy"
  role   = aws_iam_role.ecs_exec.id
  policy = AmazonECSTaskExecutionRolePolicy
}
*/

resource "aws_iam_role" "ecs_task" {
  name = "${var.appname}-task-role"
  assume_role_policy = data.aws_iam_policy_document.ecs_task_trust.json  
}

resource "aws_iam_role_policy" "ecs_task_policy" {
  name = "${var.appname}-task-policy"
  role = aws_iam_role.ecs_task.id
  policy = data.aws_iam_policy_document.ecs_task_permissions.json
}

# ------------------------------------------------------- #

/* ECS Cluster and Tasks */

resource "aws_ecs_cluster" "this" {
  name = "${var.appname}-app-cluster"

  setting {
    name  = "containerInsights"
    value = "enabled"
  }
}

/* Routing - Target Groups, Listers, Listener-Rules */

resource "aws_alb_target_group" "this" {
  name     = local.tgname
  port     = local.tgport
  protocol = var.app_protocol
  vpc_id   = var.vpc_id
}

/* Task Definition */

resource "aws_ecs_task_definition" "this" {
  depends_on = [
    aws_cloudwatch_log_group.this.name,
    aws_iam_role_policy_attachment.ecs_exec_managed_policy,
  ]

  family                   = "${var.appname}-app"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = "256"
  memory                   = "1024"
  execution_role_arn       = aws_iam_role.ecs_exec.arn
  task_role_arn            = aws_iam_role.ecs_task.arn

  runtime_platform {
    cpu_architecture        = "ARM64"
    operating_system_family = "LINUX"
  }  

  container_definitions = jsonencode([
    {
      name      = "${var.appname}-app"
      image     = "${data.aws_ecr_repository.this.name}:${image_tag}"
      essential = true
      portMappings = [{ containerPort = 80, protocol = "tcp" }]
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          awslogs-group         = aws_cloudwatch_log_group.this.name
          awslogs-region        = var.aws_region
          awslogs-stream-prefix = "slfsvc-app"
        }
      }
    }
  ])
}

resource "aws_ecs_service" "this" {
  name            = "${var.appname}-app-service"
  cluster         = aws_ecs_cluster.this.id
  task_definition = aws_ecs_task_definition.this.arn
  desired_count   = 1
  launch_type     = "FARGATE"
  enable_execute_command = true

  network_configuration {
    subnets         = var.private_ecs_subnet_ids
    security_groups = [var.ecs_security_group_id]
    assign_public_ip = false
  }

  load_balancer {
    target_group_arn = aws_alb_target_group.this.arn
    container_name   = "${var.appname}-app"
    container_port   = 80
  }

}






