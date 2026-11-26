# Naming

variable "logical_name" {
  type        = string
  description = "Short name for the stream within the app, used to build the default name."
}

variable "stream_name" {
  type        = string
  description = "Explicit stream name. When set, the generated environment-app-logical_name name is not used."
  default     = null
}

# Capacity

variable "stream_mode" {
  type        = string
  description = "Capacity mode: ON_DEMAND or PROVISIONED."
  default     = "ON_DEMAND"

  validation {
    condition     = contains(["ON_DEMAND", "PROVISIONED"], var.stream_mode)
    error_message = "stream_mode must be ON_DEMAND or PROVISIONED."
  }
}

variable "shard_count" {
  type        = number
  description = "Number of shards for a PROVISIONED stream. Must be omitted for ON_DEMAND."
  default     = null

  validation {
    condition     = var.shard_count == null || var.shard_count >= 1
    error_message = "shard_count must be at least 1."
  }
}

variable "retention_period" {
  type        = number
  description = "Hours records stay readable after they are written. AWS allows 24 to 8760; raising it above 24 costs more per GB."
  default     = 24

  validation {
    condition     = var.retention_period >= 24 && var.retention_period <= 8760
    error_message = "retention_period must be between 24 and 8760 hours."
  }
}

# Encryption

variable "encryption_type" {
  type        = string
  description = "Encryption at rest: KMS or NONE."
  default     = "KMS"

  validation {
    condition     = contains(["KMS", "NONE"], var.encryption_type)
    error_message = "encryption_type must be KMS or NONE."
  }
}

variable "kms_key_id" {
  type        = string
  description = "KMS key for at-rest encryption. Defaults to the AWS managed alias/aws/kinesis key."
  default     = "alias/aws/kinesis"
}

# Metrics

variable "shard_level_metrics" {
  type        = list(string)
  description = "Shard-level CloudWatch metrics to enable. List them explicitly; ALL is not supported."
  default     = []
}

# Tags

variable "app" {
  type        = string
  description = "Application the stream belongs to, used for the App tag."
}

variable "managed_by" {
  type        = string
  description = "Team responsible for the stream, used for the ManagedBy tag."
}

variable "environment" {
  type        = string
  description = "Deployment environment, used for the Environment tag and the default name."
}

variable "custom_tags" {
  type        = map(string)
  description = "Additional tags merged over the standard set."
  default     = {}
}
