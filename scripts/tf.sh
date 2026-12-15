#!/usr/bin/env bash
# Runs Terraform against one environment. Written and tested on Linux.
#
#   scripts/tf.sh localstack init
#   scripts/tf.sh localstack plan
#   scripts/tf.sh localstack apply
#   scripts/tf.sh localstack destroy
set -euo pipefail

die() {
  echo "error: $*" >&2
  exit 1
}

[[ $# -ge 2 ]] || die "usage: scripts/tf.sh <env> <terraform command> [args...]"

env_name=$1
command=$2
shift 2

# Only LocalStack is supported, so the script can never reach real AWS.
[[ $env_name == localstack ]] || die "unknown environment '$env_name'. Supported: localstack"

root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
var_file="envs/$env_name/terraform.tfvars"
cd "$root"

command -v terraform >/dev/null || die "terraform is not installed or not on PATH"
[[ -f $var_file ]] || die "$var_file is missing. Run: cp $var_file.example $var_file"

endpoint=${LOCALSTACK_ENDPOINT:-http://localhost.localstack.cloud:4566}
export AWS_ENDPOINT_URL=$endpoint
# S3 needs its own host name, or bucket requests fail with HTTP 500.
export AWS_ENDPOINT_URL_S3=${endpoint/localhost.localstack.cloud/s3.localhost.localstack.cloud}
export AWS_ACCESS_KEY_ID=test
export AWS_SECRET_ACCESS_KEY=test
unset AWS_PROFILE AWS_SESSION_TOKEN

args=()
case $command in
  plan | apply | destroy | refresh | import | console)
    curl -fsS -m 10 -o /dev/null "$endpoint/_localstack/health" ||
      die "LocalStack is not reachable at $endpoint. Start it first, see docs/localstack.md"
    args+=("-var-file=$var_file")
    ;;
esac

exec terraform "$command" "${args[@]}" "$@"
