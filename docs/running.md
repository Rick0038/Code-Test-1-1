# Install and run

Pick what you want to do:

| I want to | Go to | Needs |
|-----------|-------|-------|
| See the plan, create nothing | [A](#a-plan-only-no-account) | Terraform |
| Create it on LocalStack (fake AWS) | [B](#b-localstack) | Terraform, LocalStack |
| Create it on real AWS | [C](#c-real-aws) | Terraform, AWS CLI, an EKS cluster |

## What has been tested

| Path | Linux | Windows |
|------|-------|---------|
| A. Plan only | Tested | Tested |
| B. LocalStack | Tested | Tested with LocalStack in a Linux VM. Docker Desktop not tested. |
| C. Real AWS | **Not tested** | **Not tested** |

The commands that install tools come from the vendors' instructions and were not all run by us.

## 0. Install Terraform and get the code

You need Terraform 1.11 or newer and Git.

**Linux (Debian or Ubuntu)**, following [HashiCorp's instructions](https://developer.hashicorp.com/terraform/install):

```bash
sudo apt-get update && sudo apt-get install -y git wget gpg
wget -O - https://apt.releases.hashicorp.com/gpg | sudo gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg
. /etc/os-release
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $VERSION_CODENAME main" | sudo tee /etc/apt/sources.list.d/hashicorp.list
sudo apt-get update && sudo apt-get install -y terraform
```

**Windows (PowerShell)**

```powershell
winget install --id Git.Git
winget install --id Hashicorp.Terraform
```

No `winget`? Download [Git](https://git-scm.com/download/win) and [Terraform](https://developer.hashicorp.com/terraform/install), and add the folder holding `terraform.exe` to your `PATH`.

**Both:** open a new terminal, then:

```bash
terraform version
git clone https://github.com/Rick0038/Code-Test-1-1.git
cd Code-Test-1-1
```

If you received a zip file, unzip it and `cd` into the folder. Run every command below from that folder.

## A. Plan only, no account

Uses dummy credentials. It creates nothing. Use a fresh copy: after an apply, this folder holds a state file and this path no longer works.

**Linux**

```bash
cp offline_override.tf.example offline_override.tf
terraform init
terraform validate
terraform plan -var-file=envs/localstack/terraform.tfvars.example
terraform test
rm offline_override.tf
```

**Windows**

```powershell
Copy-Item offline_override.tf.example offline_override.tf
terraform init
terraform validate
terraform plan "-var-file=envs/localstack/terraform.tfvars.example"
terraform test
Remove-Item offline_override.tf
```

You should see `Plan: 8 to add` and `10 passed`.

## B. LocalStack

### B1. Start LocalStack

You need a LocalStack account and its auth token.

| Your setup | What to do |
|------------|------------|
| Linux with Docker | [Install `lstk`](localstack.md#one-time-setup-in-the-vm-debian-13), then run the Linux commands below |
| Windows with Docker Desktop (not tested) | Install [Docker Desktop](https://docs.docker.com/desktop/setup/install/windows-install/) and [Node.js](https://nodejs.org/), run `npm install -g @localstack/lstk`, then the Windows commands below |
| Windows with a Linux VM | Follow [localstack.md](localstack.md), then continue at B2 |

**Linux**

```bash
read -rsp "Token: " LOCALSTACK_AUTH_TOKEN; export LOCALSTACK_AUTH_TOKEN; echo
lstk start --type aws
```

**Windows**

```powershell
$env:LOCALSTACK_AUTH_TOKEN = Read-Host "Token"
lstk start --type aws
```

### B2. Create the resources

**Linux, with the helper script**

```bash
cp envs/localstack/terraform.tfvars.example envs/localstack/terraform.tfvars
bash scripts/tf.sh localstack init
bash scripts/tf.sh localstack apply
```

Type `yes` when asked. The script points Terraform at LocalStack with fake keys, so it cannot reach real AWS. It is written and tested for Linux only. If LocalStack is elsewhere, set `LOCALSTACK_ENDPOINT`.

**Windows**

```powershell
$env:AWS_ENDPOINT_URL      = 'http://localhost.localstack.cloud:4566'
$env:AWS_ENDPOINT_URL_S3   = 'http://s3.localhost.localstack.cloud:4566'
$env:AWS_ACCESS_KEY_ID     = 'test'
$env:AWS_SECRET_ACCESS_KEY = 'test'

Copy-Item envs/localstack/terraform.tfvars.example envs/localstack/terraform.tfvars
terraform init
terraform apply "-var-file=envs/localstack/terraform.tfvars"
```

Both endpoint lines are needed. Without the S3 one, creating a bucket hangs.

### B3. Check, then remove

```bash
terraform output
```

You should see one bucket name and one role ARN per team.

**Linux:** `bash scripts/tf.sh localstack destroy`

**Windows:** `terraform destroy "-var-file=envs/localstack/terraform.tfvars"`

## C. Real AWS

> These steps have not been run against a real account. Read the plan before you type `yes`.

Before you start:

- **Use a fresh copy of the code**, not one you used with LocalStack. They would share a state file.
- **Use a new terminal**, so no LocalStack variables are set. Do not create `offline_override.tf`.
- You need permission to create S3 buckets and IAM roles, and an existing EKS cluster.

### C1. Sign in

Install the [AWS CLI](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html), sign in (`aws configure sso` or `aws configure`), then check you are in the right account:

```bash
aws sts get-caller-identity
```

### C2. Find the cluster's OIDC provider

Replace the cluster name and region:

```bash
aws eks describe-cluster --name my-cluster --region eu-west-1 --query "cluster.identity.oidc.issuer" --output text
aws iam list-open-id-connect-providers
```

The first command prints a URL ending in an ID. The second must list an ARN ending in the same ID. That ARN is your `oidc_provider_arn`. If it is missing, ask whoever runs the cluster to [create the provider](https://docs.aws.amazon.com/eks/latest/userguide/enable-iam-roles-for-service-accounts.html).

### C3. Set your values

**Linux:** `cp envs/dev/terraform.tfvars.example envs/dev/terraform.tfvars`

**Windows:** `Copy-Item envs/dev/terraform.tfvars.example envs/dev/terraform.tfvars`

Edit `envs/dev/terraform.tfvars`: region, `oidc_provider_arn`, and your team, namespace and service account.

### C4. Create

```bash
terraform init
terraform plan "-var-file=envs/dev/terraform.tfvars"
terraform apply "-var-file=envs/dev/terraform.tfvars"
```

Keep the `terraform.tfstate` file it writes. Terraform needs it to change or remove these resources.

### C5. Connect the service

Use the role ARN from `terraform output`:

```bash
kubectl annotate serviceaccount payments-api -n payments eks.amazonaws.com/role-arn=<role ARN>
```

Then restart the service's pods. Full steps, including the bucket name and how to check it: [connect-pod.md](connect-pod.md).

### C6. Remove

```bash
terraform destroy "-var-file=envs/dev/terraform.tfvars"
```

A bucket that holds objects is not deleted. This protects data. Empty it first in the S3 console, including old versions.

## Add a team

Add one entry to `teams` in your `tfvars` file, then apply again:

```hcl
teams = {
  payments = { namespace = "payments", service_account_name = "payments-api" }
  billing  = { namespace = "billing", service_account_name = "billing-worker" }
}
```
