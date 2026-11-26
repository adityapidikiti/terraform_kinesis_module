# Guardrails: invalid input must be rejected at plan time.
#   terraform test -filter=validation.tftest.hcl

mock_provider "aws" {}

run "accepts_valid_stream" {
  command = plan

  module {
    source = "../"
  }

  variables {
    logical_name = "ok"
    app          = "t"
    managed_by   = "t"
    environment  = "dev"
  }
}

run "rejects_unknown_stream_mode" {
  command = plan

  module {
    source = "../"
  }

  variables {
    logical_name = "bad"
    stream_mode  = "AUTO"
    app          = "t"
    managed_by   = "t"
    environment  = "dev"
  }

  expect_failures = [var.stream_mode]
}

run "rejects_zero_shards" {
  command = plan

  module {
    source = "../"
  }

  variables {
    logical_name = "bad"
    stream_mode  = "PROVISIONED"
    shard_count  = 0
    app          = "t"
    managed_by   = "t"
    environment  = "dev"
  }

  expect_failures = [var.shard_count]
}

run "rejects_retention_below_minimum" {
  command = plan

  module {
    source = "../"
  }

  variables {
    logical_name     = "bad"
    retention_period = 12
    app              = "t"
    managed_by       = "t"
    environment      = "dev"
  }

  expect_failures = [var.retention_period]
}

run "rejects_retention_above_maximum" {
  command = plan

  module {
    source = "../"
  }

  variables {
    logical_name     = "bad"
    retention_period = 9000
    app              = "t"
    managed_by       = "t"
    environment      = "dev"
  }

  expect_failures = [var.retention_period]
}

run "rejects_unknown_encryption_type" {
  command = plan

  module {
    source = "../"
  }

  variables {
    logical_name    = "bad"
    encryption_type = "AES256"
    app             = "t"
    managed_by      = "t"
    environment     = "dev"
  }

  expect_failures = [var.encryption_type]
}

run "rejects_shard_count_on_on_demand" {
  command = plan

  module {
    source = "../"
  }

  variables {
    logical_name = "bad"
    stream_mode  = "ON_DEMAND"
    shard_count  = 2
    app          = "t"
    managed_by   = "t"
    environment  = "dev"
  }

  expect_failures = [aws_kinesis_stream.this]
}

run "rejects_provisioned_without_shard_count" {
  command = plan

  module {
    source = "../"
  }

  variables {
    logical_name = "bad"
    stream_mode  = "PROVISIONED"
    app          = "t"
    managed_by   = "t"
    environment  = "dev"
  }

  expect_failures = [aws_kinesis_stream.this]
}

run "rejects_kms_key_with_encryption_disabled" {
  command = plan

  module {
    source = "../"
  }

  variables {
    logical_name    = "bad"
    encryption_type = "NONE"
    kms_key_id      = "alias/aws/kinesis"
    app             = "t"
    managed_by      = "t"
    environment     = "dev"
  }

  expect_failures = [aws_kinesis_stream.this]
}
