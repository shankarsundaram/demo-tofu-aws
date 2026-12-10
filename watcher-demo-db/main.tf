##
# Watcher demo database.
#
# One small PostgreSQL instance managed by this repository, so a change made
# by hand in the AWS console shows up as drift. Private, encrypted, and the
# master password is generated and kept by RDS in Secrets Manager, never in
# this repository or in state.
#
# Delete it straight after the demo: deletion protection is off and no final
# snapshot is kept, so a destroy leaves nothing billable behind.
##

locals {
  tags = {
    Name        = var.identifier
    Environment = "production"
    ManagedBy   = "opentofu"
    Repository  = "demo-tofu-aws/watcher-demo-db"
    Purpose     = "day2ops-watcher-demo"
  }
}

# No inbound rules: nothing needs to connect for the demo, so the database
# is reachable from nowhere, not even the rest of the VPC.
resource "aws_security_group" "watcher_demo_db" {
  name        = "${var.identifier}-sg"
  description = "Watcher demo database: no inbound access."
  tags        = local.tags
}

resource "aws_db_instance" "watcher_demo" {
  identifier     = var.identifier
  engine         = "postgres"
  instance_class = var.instance_class

  # PostgreSQL 15 and later on RDS default rds.force_ssl to 1, so every
  # connection must use TLS.
  engine_version = "17"

  vpc_security_group_ids = [aws_security_group.watcher_demo_db.id]

  allocated_storage = var.allocated_storage_gib
  storage_type      = "gp3"
  storage_encrypted = true

  db_name                     = "watcher_demo"
  username                    = "watcher_admin"
  manage_master_user_password = true

  multi_az            = var.multi_az
  publicly_accessible = false

  backup_retention_period  = var.backup_retention_days
  backup_window            = "07:00-08:00"
  maintenance_window       = "sun:08:30-sun:09:30"
  delete_automated_backups = true

  deletion_protection = false
  skip_final_snapshot = true

  tags = local.tags
}

resource "aws_cloudwatch_metric_alarm" "watcher_demo_cpu" {
  alarm_name          = "${var.identifier}-cpu-high"
  alarm_description   = "Average CPU on ${var.identifier} is above ${var.cpu_alarm_threshold_percent}% for 10 minutes."
  namespace           = "AWS/RDS"
  metric_name         = "CPUUtilization"
  statistic           = "Average"
  period              = 300
  evaluation_periods  = 2
  threshold           = var.cpu_alarm_threshold_percent
  comparison_operator = "GreaterThanThreshold"
  treat_missing_data  = "missing"
  alarm_actions       = var.alarm_action_arns
  ok_actions          = var.alarm_action_arns

  dimensions = {
    DBInstanceIdentifier = aws_db_instance.watcher_demo.identifier
  }

  tags = local.tags
}
