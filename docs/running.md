# How to run

Needs Terraform 1.11 or newer. Run every command from the project folder.

This code was tested against LocalStack running in a Linux VM. **The helper script is written for Linux and was tested only on Linux.** The plain Terraform commands below do not need it.

## With the helper script (Linux)

```bash
cp envs/localstack/terraform.tfvars.example envs/localstack/terraform.tfvars   # first time only
bash scripts/tf.sh localstack init
bash scripts/tf.sh localstack plan
bash scripts/tf.sh localstack apply
bash scripts/tf.sh localstack destroy
```

The script picks the `tfvars` file, points Terraform at LocalStack with fake keys, and stops with a message if something is missing. It supports only `localstack`, so it cannot reach real AWS. Set `LOCALSTACK_ENDPOINT` if LocalStack is not on `http://localhost.localstack.cloud:4566`.

## Plain Terraform: plan without AWS or LocalStack

Uses dummy credentials. This creates nothing. Run it where there is no `terraform.tfstate` from an earlier apply, or Terraform tries to check those resources on real AWS and fails.

Linux or macOS:

```bash
cp offline_override.tf.example offline_override.tf
terraform init
terraform validate
terraform plan -var-file=envs/localstack/terraform.tfvars.example
rm offline_override.tf
```

Windows PowerShell:

```powershell
Copy-Item offline_override.tf.example offline_override.tf
terraform init
terraform validate
terraform plan "-var-file=envs/localstack/terraform.tfvars.example"
Remove-Item offline_override.tf
```

## Plain Terraform: against LocalStack

Start LocalStack first: see [localstack.md](localstack.md). Delete `offline_override.tf` if it exists.

Linux or macOS:

```bash
export AWS_ENDPOINT_URL=http://localhost.localstack.cloud:4566
export AWS_ENDPOINT_URL_S3=http://s3.localhost.localstack.cloud:4566
export AWS_ACCESS_KEY_ID=test AWS_SECRET_ACCESS_KEY=test
```

Windows PowerShell:

```powershell
$env:AWS_ENDPOINT_URL      = 'http://localhost.localstack.cloud:4566'
$env:AWS_ENDPOINT_URL_S3   = 'http://s3.localhost.localstack.cloud:4566'
$env:AWS_ACCESS_KEY_ID     = 'test'
$env:AWS_SECRET_ACCESS_KEY = 'test'
```

Then, on any platform:

```bash
terraform init
terraform apply "-var-file=envs/localstack/terraform.tfvars"
terraform output
terraform destroy "-var-file=envs/localstack/terraform.tfvars"
```

## Tests

No account or LocalStack needed. Run `terraform init` first.

```bash
terraform test
```

## Add a team

Add one entry to `teams` in the `tfvars` file and apply:

```hcl
teams = {
  payments = { namespace = "payments", service_account_name = "payments-api" }
  billing  = { namespace = "billing", service_account_name = "billing-worker" }
}
```

Then the team sets this annotation on its Kubernetes service account, with its ARN from the `role_arns` output:

```yaml
eks.amazonaws.com/role-arn: <role ARN>
```
