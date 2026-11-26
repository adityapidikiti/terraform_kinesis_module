# terraform_kinesis_module

Terraform module for a Kinesis Data Stream with at-rest encryption, explicit
capacity mode and the house tag set.

## What it creates

- One Kinesis Data Stream, in `ON_DEMAND` or `PROVISIONED` mode
- Nothing else — there are no VPC, IAM or account lookups, so the module works
  in any account

## Usage

On-demand, the default and the right starting point for most workloads:

```hcl
module "events" {
  source = "github.com/adityapidikiti/terraform_kinesis_module"

  logical_name = "events"

  app         = "orders"
  managed_by  = "platform"
  environment = "prod"
}
```

Provisioned, when you need predictable throughput or shard-level metrics:

```hcl
module "ingest" {
  source = "github.com/adityapidikiti/terraform_kinesis_module"

  logical_name = "ingest"
  stream_mode  = "PROVISIONED"
  shard_count  = 4

  retention_period    = 168
  shard_level_metrics = ["IncomingRecords", "OutgoingRecords"]

  app         = "orders"
  managed_by  = "platform"
  environment = "prod"
}
```

## Things worth knowing

- **`shard_count` is not sent for `ON_DEMAND` streams.** AWS rejects the
  combination, so the module drops it. Asking for both is a plan-time error
  rather than a failed apply.
- **`retention_period` defaults to the AWS minimum of 24 hours.** Raising it
  costs more per GB stored. The module allows the full 24 to 8760 range, and
  rejects anything outside it.
- **Encryption is on by default** with the AWS managed `alias/aws/kinesis` key.
  Set `kms_key_id` for a customer managed key, or `encryption_type = "NONE"` to
  opt out — and then `kms_key_id` must be null.
- **`shard_level_metrics` is empty by default.** Every shard-level metric is
  billed per shard, so enabling `ALL` on a large stream is an easy way to grow a
  CloudWatch bill. Name the metrics you actually chart.

<!-- BEGIN_TF_DOCS -->
## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| app | Application the stream belongs to, used for the App tag. | `string` | n/a | yes |
| custom_tags | Additional tags merged over the standard set. | `map(string)` | `{}` | no |
| encryption_type | Encryption at rest: KMS or NONE. | `string` | `"KMS"` | no |
| environment | Deployment environment, used for the Environment tag and the default name. | `string` | n/a | yes |
| kms_key_id | KMS key for at-rest encryption. Defaults to the AWS managed alias/aws/kinesis key. | `string` | `"alias/aws/kinesis"` | no |
| logical_name | Short name for the stream within the app, used to build the default name. | `string` | n/a | yes |
| managed_by | Team responsible for the stream, used for the ManagedBy tag. | `string` | n/a | yes |
| retention_period | Hours records stay readable after they are written. AWS allows 24 to 8760; raising it above 24 costs more per GB. | `number` | `24` | no |
| shard_count | Number of shards for a PROVISIONED stream. Must be omitted for ON_DEMAND. | `number` | `null` | no |
| shard_level_metrics | Shard-level CloudWatch metrics to enable. List them explicitly; ALL is not supported. | `list(string)` | `[]` | no |
| stream_mode | Capacity mode: ON_DEMAND or PROVISIONED. | `string` | `"ON_DEMAND"` | no |
| stream_name | Explicit stream name. When set, the generated environment-app-logical_name name is not used. | `string` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| arn | Stream ARN, for IAM policies and consumer configuration. |
| name | Stream name. |
| retention_period | Retention period in hours. |
| shard_count | Shard count for a PROVISIONED stream. Null for ON_DEMAND. |
| stream_mode | Effective capacity mode. |
| tags | Tags applied to the stream. |
<!-- END_TF_DOCS -->
