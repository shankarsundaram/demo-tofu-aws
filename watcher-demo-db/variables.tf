##
# Watcher demo database: settings.
#
# Defaults are the smallest that still show the Watcher scenario: a
# production-style database with a standby copy (Multi-AZ), a 7-day backup
# window and a CPU alarm.
##

variable "region" {
  description = "AWS region the database runs in."
  type        = string
  default     = "us-east-1"
}

variable "identifier" {
  description = "RDS identifier. Lowercase letters, digits and hyphens only."
  type        = string
  default     = "watcher-demo-db"
  validation {
    condition     = can(regex("^[a-z][-a-z0-9]{0,62}$", var.identifier))
    error_message = "Use 1-63 lowercase letters, digits or hyphens, starting with a letter."
  }
}

variable "instance_class" {
  description = "RDS instance class. db.t4g.micro is the smallest Graviton class."
  type        = string
  default     = "db.t4g.micro"
}

variable "allocated_storage_gib" {
  description = "Storage in GiB. 20 is the RDS minimum for gp3."
  type        = number
  default     = 20
  validation {
    condition     = var.allocated_storage_gib >= 20 && var.allocated_storage_gib <= 100
    error_message = "Use between 20 and 100 GiB."
  }
}

variable "multi_az" {
  description = "Keep a standby copy in a second Availability Zone."
  type        = bool
  default     = true
}

variable "backup_retention_days" {
  description = "Days of automated backups to keep."
  type        = number
  default     = 7
  validation {
    condition     = var.backup_retention_days >= 1 && var.backup_retention_days <= 35
    error_message = "Use between 1 and 35 days."
  }
}

variable "cpu_alarm_threshold_percent" {
  description = "Average CPU percent that raises the alarm."
  type        = number
  default     = 80
  validation {
    condition     = var.cpu_alarm_threshold_percent > 0 && var.cpu_alarm_threshold_percent <= 100
    error_message = "Use a percent between 1 and 100."
  }
}

variable "alarm_action_arns" {
  description = "SNS topic ARNs notified when the CPU alarm fires or clears. Empty keeps the alarm visible in CloudWatch only."
  type        = list(string)
  default     = []
}
