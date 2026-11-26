# Provider is mocked, so this needs no AWS credentials and creates nothing.
#   terraform test -filter=plan.tftest.hcl

mock_provider "aws" {}

run "name_is_generated_from_environment_app_and_logical_name" {
  command = plan

  assert {
    condition     = module.on_demand.name == "dev-terraform-kinesis-tests-events"
    error_message = "Stream name should be environment-app-logical_name."
  }
}

run "explicit_stream_name_wins" {
  command = plan

  assert {
    condition     = module.explicit_name.name == "my-own-stream"
    error_message = "An explicit stream_name should override the generated one."
  }
}

run "on_demand_streams_have_no_shard_count" {
  command = plan

  assert {
    condition     = module.on_demand.stream_mode == "ON_DEMAND"
    error_message = "The default capacity mode is ON_DEMAND."
  }

  assert {
    condition     = module.on_demand.shard_count == null
    error_message = "shard_count must not be sent for an ON_DEMAND stream."
  }
}

run "provisioned_streams_keep_their_shard_count" {
  command = plan

  assert {
    condition     = module.provisioned.shard_count == 3
    error_message = "A PROVISIONED stream should keep the requested shard count."
  }

  assert {
    condition     = module.provisioned.retention_period == 168
    error_message = "retention_period should be passed through."
  }
}

run "retention_period_defaults_to_24_hours" {
  command = plan

  assert {
    condition     = module.on_demand.retention_period == 24
    error_message = "Retention should default to the AWS minimum of 24 hours."
  }
}

run "tags_follow_the_module_standard" {
  command = plan

  assert {
    condition     = module.on_demand.tags["Name"] == "dev-terraform-kinesis-tests-events"
    error_message = "Name tag should be the stream name."
  }

  assert {
    condition     = module.on_demand.tags["App"] == "terraform-kinesis-tests"
    error_message = "App tag should follow the app input."
  }

  assert {
    condition     = module.on_demand.tags["ManagedBy"] == "platform"
    error_message = "ManagedBy tag should follow the managed_by input."
  }

  assert {
    condition     = module.on_demand.tags["Environment"] == "dev"
    error_message = "Environment tag should follow the environment input."
  }

  assert {
    condition     = module.on_demand.tags["Provisioner"] == "Terraform"
    error_message = "Provisioner tag should always be Terraform."
  }
}

run "custom_tags_merge_over_the_standard_set" {
  command = plan

  assert {
    condition     = module.production.tags["Owner"] == "data-team"
    error_message = "Custom tags should be merged into the tag set."
  }

  assert {
    condition     = module.production.tags["Environment"] == "prod"
    error_message = "Custom tags must not remove the standard tags."
  }
}
