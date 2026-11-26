locals {
  stream_name = var.stream_name != null ? var.stream_name : "${var.environment}-${var.app}-${var.logical_name}"

  # ON_DEMAND streams manage their own capacity; sending shard_count alongside
  # stream_mode ON_DEMAND is an API error, so it is dropped rather than passed.
  is_on_demand = var.stream_mode == "ON_DEMAND"
  shard_count  = local.is_on_demand ? null : var.shard_count

  kms_key_id = var.encryption_type == "KMS" ? var.kms_key_id : null

  tags = merge(
    {
      Name        = local.stream_name
      App         = var.app
      ManagedBy   = var.managed_by
      Environment = var.environment
      Provisioner = "Terraform"
    },
    var.custom_tags
  )
}

resource "aws_kinesis_stream" "this" {
  name = local.stream_name

  shard_count         = local.shard_count
  retention_period    = var.retention_period
  shard_level_metrics = var.shard_level_metrics

  encryption_type = var.encryption_type
  kms_key_id      = local.kms_key_id

  stream_mode_details {
    stream_mode = var.stream_mode
  }

  tags = local.tags

  lifecycle {
    precondition {
      condition     = !local.is_on_demand || var.shard_count == null
      error_message = "shard_count is set by AWS on an ON_DEMAND stream; omit it or switch to PROVISIONED."
    }

    precondition {
      condition     = local.is_on_demand || var.shard_count != null
      error_message = "A PROVISIONED stream needs shard_count."
    }

    precondition {
      condition     = var.encryption_type == "KMS" || var.kms_key_id == null
      error_message = "kms_key_id is meaningless when encryption_type is NONE."
    }
  }
}
