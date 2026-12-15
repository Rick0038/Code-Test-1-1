# Design

## How the service gets access

No long-lived keys. The pod swaps its service account token for temporary AWS credentials (IRSA). Setup steps: [connect-pod.md](connect-pod.md).

```mermaid
sequenceDiagram
    participant Pod as Pod (service account payments-api)
    participant STS as AWS STS
    participant S3 as Team bucket
    Note over Pod: EKS mounts a signed service account token
    Pod->>STS: AssumeRoleWithWebIdentity (token, role ARN)
    STS->>STS: Verify signature, then match sub and aud in the trust policy
    STS-->>Pod: Temporary credentials
    Pod->>S3: GetObject / PutObject on objects in this bucket
    S3-->>Pod: Allowed by the role policy
```

## What gets created for each team

```mermaid
flowchart LR
    OIDC["EKS OIDC provider<br/>(already exists)"]
    SA["Service account<br/>namespace/name"]

    subgraph team["Created per team"]
        Role["IAM role<br/>team-s3-access"]
        Policy["Inline policy<br/>Get, Put, AbortMultipartUpload"]
        subgraph bucket["S3 bucket: team-account_id"]
            Objects["Objects"]
            Guard["Private, encrypted, versioned,<br/>TLS only, ACLs off"]
        end
    end

    SA -- "only this one may assume" --> Role
    OIDC -- "trusted issuer" --> Role
    Role --> Policy
    Policy -- "bucket/* only" --> Objects
```

## How the code is put together

One module per job. The root only connects them, once for each entry in `teams`.

```mermaid
flowchart LR
    Vars["terraform.tfvars<br/>teams, OIDC ARN, region"] --> Root["Root: main.tf"]
    Root -- "for_each team" --> Bucket["modules/s3-bucket"]
    Root -- "for_each team" --> Role["modules/irsa-s3-role"]
    Bucket -- "bucket_arn" --> Role
    Bucket --> Names["output: bucket_names"]
    Role --> Arns["output: role_arns"]
```

## How it was tested

```mermaid
flowchart LR
    subgraph win["Windows"]
        TF["terraform"]
    end
    subgraph vm["Linux VM"]
        Script["scripts/tf.sh"]
        LS["LocalStack in Docker<br/>port 4566"]
    end
    TF -- "SSH tunnel" --> LS
    Script --> LS
```

| Check | How |
|-------|-----|
| Syntax and types | `terraform validate` |
| Input rules and least privilege | `terraform test`, mocked provider |
| Plan | Dummy credentials: [plan-output.txt](plan-output.txt) |
| Resources can be created | Apply, second plan and destroy on LocalStack |
| Other access is refused | **Not tested.** It needs AWS, or LocalStack with IAM enforcement. |

Remote state is designed but not built: [remote-state.md](remote-state.md).
