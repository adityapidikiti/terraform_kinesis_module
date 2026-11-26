provider "aws" {
  region = "us-east-1"
}

module "on_demand" {
  source = "../"

  logical_name = "events"

  app         = "terraform-kinesis-tests"
  managed_by  = "platform"
  environment = "dev"
}

module "provisioned" {
  source = "../"

  logical_name = "ingest"
  stream_mode  = "PROVISIONED"
  shard_count  = 3

  retention_period    = 168
  shard_level_metrics = ["IncomingRecords", "OutgoingRecords"]

  app         = "terraform-kinesis-tests"
  managed_by  = "platform"
  environment = "dev"
}

module "explicit_name" {
  source = "../"

  stream_name  = "my-own-stream"
  logical_name = "ignored"

  app         = "terraform-kinesis-tests"
  managed_by  = "platform"
  environment = "dev"
}

module "production" {
  source = "../"

  logical_name = "audit"

  app         = "terraform-kinesis-tests"
  managed_by  = "platform"
  environment = "prod"

  custom_tags = {
    Owner = "data-team"
  }
}

module "unencrypted" {
  source = "../"

  logical_name    = "plain"
  encryption_type = "NONE"
  kms_key_id      = null

  app         = "terraform-kinesis-tests"
  managed_by  = "platform"
  environment = "dev"
}
