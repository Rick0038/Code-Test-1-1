# Testing on LocalStack

This is the setup we used, with LocalStack in a Linux VM. For general install and run steps see [running.md](running.md).

LocalStack runs in Docker inside a Linux VM. Terraform runs on Windows and reaches it through an SSH tunnel.

```
Windows: terraform --> localhost:4566 --(SSH tunnel)--> VM: LocalStack container
```

This is optional. The exercise accepts a plan with dummy credentials.

Below, `<user>` is the VM user and the VM's SSH port is forwarded to `127.0.0.1:2222`. Change both to match your VM.

## One-time setup in the VM (Debian 13)

```bash
sudo apt-get update
sudo apt-get install -y --no-install-recommends docker.io docker-cli ca-certificates curl
sudo usermod -aG docker "$USER"    # gives root-level access; log out and in again

base=https://github.com/localstack/lstk/releases/download/v2.1.1
file=lstk_2.1.1_linux_amd64.tar.gz
curl -fsSLO "$base/$file"
curl -fsSLO "$base/checksums.txt"
grep " $file\$" checksums.txt | sha256sum -c -
tar xzf "$file" lstk
mkdir -p ~/.local/bin && install -m 755 lstk ~/.local/bin/lstk
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc
```

The LocalStack image is about 1.1 GB, so keep a few GB of disk free.

## Each session

**1. Start LocalStack (in the VM).** `read -s` keeps the token out of the shell history. To keep the token in a file instead, copy `.env.example` to `.env`, which git ignores.

```bash
read -rsp "Token: " LOCALSTACK_AUTH_TOKEN; export LOCALSTACK_AUTH_TOKEN; echo
lstk start --type aws
lstk status
```

**2. Open the tunnel (Windows, leave it running).** After the password it prints nothing. That is normal.

```powershell
ssh -p 2222 -N -L 4566:127.0.0.1:4566 <user>@127.0.0.1
```

**3. Run Terraform (second Windows terminal, in the project folder).**

```powershell
$env:AWS_ENDPOINT_URL      = 'http://localhost.localstack.cloud:4566'
$env:AWS_ENDPOINT_URL_S3   = 'http://s3.localhost.localstack.cloud:4566'
$env:AWS_ACCESS_KEY_ID     = 'test'
$env:AWS_SECRET_ACCESS_KEY = 'test'

Copy-Item envs/localstack/terraform.tfvars.example envs/localstack/terraform.tfvars   # first time only
terraform init
terraform apply -var-file=envs/localstack/terraform.tfvars
terraform output
```

These variables last only for that terminal window.

To run Terraform inside the VM instead, install Terraform there, copy the project over and use the helper script: see [running.md](running.md). No tunnel is needed then.

**4. Stop.** In the VM: `lstk stop`. Close the tunnel with `Ctrl+C`.

## Problems we hit

| Symptom | Cause | Fix |
|---------|-------|-----|
| Bucket stays "Still creating..." and LocalStack logs `PUT / => 500` | `AWS_ENDPOINT_URL_S3` is not set, so LocalStack does not recognise the bucket hostname | Set it as above |
| `lstk: command not found` in the VM | `~/.bash_profile` exists, so `~/.profile` is not read | Set `PATH` in `~/.bashrc` |
| Resources are gone after a restart | Persistence is off | Apply again |

## What this proves
The resources can be created and their settings read back. It does not prove that AWS or LocalStack would block other access.
