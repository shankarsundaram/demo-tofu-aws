output "db_instance_arn" {
  description = "ARN of the Watcher demo database."
  value       = aws_db_instance.watcher_demo.arn
}

output "db_instance_endpoint" {
  description = "Private endpoint of the Watcher demo database."
  value       = aws_db_instance.watcher_demo.endpoint
}

output "cpu_alarm_name" {
  description = "Name of the CPU alarm on the Watcher demo database."
  value       = aws_cloudwatch_metric_alarm.watcher_demo_cpu.alarm_name
}
