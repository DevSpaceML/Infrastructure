
data "aws_caller_identity" "current" {}

data "aws_alb" "this" {
  arn = var.alb_arn
}

data "aws_ecr_repository" "this" {
  for_each = var.fargate
  name     = each.value.repo
}

/* CloudWatch Log group fargate application */
resource "aws_cloudwatch_log_group" "this" {
  for_each          = var.fargate 
  name              = "/ecs/${each.value.appname}"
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

/* Permissions for ecs-execution  */

data "aws_iam_policy_document" "ecs_execution_permissions" {
  source_policy_documents = var.execution_role_extra_policy_jsons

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
    resources = [data.ecr_repository.this[each.key].arn]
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
    resources = ["arn:aws:logs:${var.aws_region}:${data.aws_caller_identity.current.account_id}:log-group:/ecs/${each.value.appname}:*",
                 "arn:aws:logs:${var.aws_region}:${data.aws_caller_identity.current.account_id}:log-group:/ecs/${each.value.appname}:log-stream:*"]
  }
}

/* ecs-task permissions */

data "aws_iam_policy_document" "ecs_task_permissions" {
  source_policy_documents = var.task_role_extra_policy_jsons
  
  statement {  
    sid     = "EC2Permissions"
    effect  = "Allow"
    actions = ["ec2:describeVpcs", 
               "ec2:describeSubnets", 
               "ec2:describeSecurityGroups", 
               "ssmmessages:CreateControlChannel", 
               "ssmmessages:CreateDataChannel", 
               "ssmmessages:OpenControlChannel", 
               "ssmmessages:OpenDataChannel"]
    resources = ["*"]
  }
}

# --- IAM Roles and Policy Attachments --- #

# IAM roles for ECS tasks and execution
resource "aws_iam_role" "ecs_exec_role" {
  for_each           = var.fargate
  name               = "${each.value.appname}-execution-role"
  assume_role_policy = data.aws_iam_policy_document.ecs_execution_permissions.json
}

resource "aws_iam_role_policy_attachment" "ecs_exec_managed_policy" {
  for_each   = var.fargate
  role       = aws_iam_role.ecs_exec_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

resource "aws_iam_role" "ecs_task_role" {
  for_each = var.fargate
  name = "${each.value.appname}-task-role"
  assume_role_policy = data.aws_iam_policy_document.ecs_task_trust.json  
}

resource "aws_iam_role_policy" "ecs_task_policy" {
  for_each = var.fargate
  name     = "${each.value.appname}-task-policy"
  role     = aws_iam_role.ecs_task_role[each.key].id
  policy   = data.aws_iam_policy_document.ecs_task_permissions.json
}

# ------------------------------------------------------- #

/* ECS Cluster and Tasks */

resource "aws_ecs_cluster" "this" {
  for_each = var.fargate
  name     = "${each.value.appname}-ecs"

  setting {
    name  = "containerInsights"
    value = "enabled"
  }
}

/* Routing - Target Groups, Listeners, Listener-Rules */

resource "aws_alb_target_group" "this" {
  for_each = var.fargate
  
  name     = "tg-${var.env}-${each.value.appname}"
  port     = each.value.port
  protocol = each.value.protocol
  vpc_id   = var.vpc_id
}

resource "aws_lb_lister_rule" "app" {
  for_each = var.fargate

  listener = var.listener_arn

  action {
    type = "forward"
    target_group_arn = aws_lb_target_group.app[each.key].arn
  }

  condition {
    host_header {
      values = [each.value.host_url]
    }
  }
}

/* Task Definition */

resource "aws_ecs_task_definition" "this" {
  for_each = var.fargate

  depends_on = [aws_cloudwatch_log_group.this, aws_iam_role_policy.ecs_exec_policy]

  family                   = "${each.value.appname}-app"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = "256"
  memory                   = "1024"
  execution_role_arn       = aws_iam_role.ecs_exec_role[each.key].arn
  task_role_arn            = aws_iam_role.ecs_task_role[each.key].arn

  runtime_platform {
    cpu_architecture        = "ARM64"
    operating_system_family = "LINUX"
  }  

  container_definitions = jsonencode([
    {
      name         = "${each.value.appname}-app"
      image        = "${data.aws_ecr_repository.this[each.key].repository_url}:${each.value.image_tag}"
      essential    = true
      portMappings = [{ containerPort = each.value.port, protocol = "tcp" }]
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          awslogs-group         = aws_cloudwatch_log_group.this[each.key].name
          awslogs-region        = var.aws_region
          awslogs-stream-prefix = "${each.value.appname}-app"
        }
      }
    }
  ])
}

resource "aws_ecs_service" "this" {
  for_each        = var.fargate

  name            = "${each.value.appname}-service"
  cluster         = aws_ecs_cluster.this[each.key].id
  task_definition = aws_ecs_task_definition.this[each.key].arn
  desired_count   = 1
  launch_type     = "FARGATE"
  enable_execute_command = true

  network_configuration {
    subnets          = each.value.subnet_id_list
    security_groups  = [each.value.security_group_id]
    assign_public_ip = false
  }

  load_balancer {
    target_group_arn = aws_alb_target_group.this[each.key].arn
    container_name   = "${each.value.appname}-app"
    container_port   = each.value.port
  }

}






