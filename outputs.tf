output "name" {
  value       = local.stream_name
  description = "Stream name."
}

output "arn" {
  value       = aws_kinesis_stream.this.arn
  description = "Stream ARN, for IAM policies and consumer configuration."
}

output "stream_mode" {
  value       = var.stream_mode
  description = "Effective capacity mode."
}

output "shard_count" {
  value       = local.shard_count
  description = "Shard count for a PROVISIONED stream. Null for ON_DEMAND."
}

output "retention_period" {
  value       = var.retention_period
  description = "Retention period in hours."
}

output "tags" {
  value       = local.tags
  description = "Tags applied to the stream."
}
