# Remote state: our strategy

**Status: designed, not built.** The code uses local Terraform state. Nothing described as "planned" below exists or has been tested.

## Decision

We describe remote state instead of building it.

- The exercise asks for a bucket, a role and a policy. It does not ask for remote state, and nothing has to be applied.
- It is meant to take about an hour, and says a finished small solution beats a bigger one. We estimate at least 30 more minutes to build and test this.
- It adds a second Terraform configuration, a fixed install order and a risky delete path, which is more to review than the task itself.

**What we accept by doing this:** state lives on one machine, with no locking, no history beyond Terraform's single backup file, and no sharing. That is fine for one person testing on LocalStack. It is not fine for a team, so it is the first thing to build before real use.

## Design

### Two modes

| Mode | State | For |
|------|-------|-----|
| Core (today, default) | Local file | Exactly what the exercise asks |
| Full (planned) | S3 bucket, encrypted and locked | Real team use |

Full mode is opt-in. The root code keeps no `backend` block. The script would add one with an ignored `backend_override.tf`, so a reviewer's steps do not change.

### Install order

The state bucket must exist before Terraform can store anything in it.

```mermaid
flowchart TD
    A["1. bootstrap: create the state bucket<br/>bootstrap/state, its own local state"]
    B["2. configure: write backend.hcl and backend_override.tf"]
    C["3. init with the backend config<br/>migrate-state if local state exists"]
    D["4. apply: bucket, role and policy per team"]
    A --> B --> C --> D
```

Removal runs in reverse, because the state of the team resources is inside the state bucket.

### Script commands

| Command | Exists? | Creates or removes |
|---------|---------|--------------------|
| `tf.sh localstack apply` | Yes | Team buckets, roles, policies |
| `tf.sh localstack destroy` | Yes | The same, and nothing else |
| `tf.sh localstack bootstrap` | Planned | State bucket, then switches to full mode |
| `tf.sh localstack purge` | Planned | **Everything**: team resources, state bucket, local state and backend files |

`destroy` is the everyday command. `purge` is for resetting a test environment:

1. Ask the user to type the environment name.
2. Allow deleting non-empty buckets (`force_destroy`), and apply that change.
3. Destroy the team resources.
4. Remove the backend override and destroy the state bucket, including old object versions.
5. Delete the local state and `backend.hcl`.

`purge` would be offered for LocalStack only.

### State bucket settings

Versioning, SSE-S3, all public access blocked, TLS only, and `use_lockfile = true` for locking. DynamoDB locking is deprecated.

```hcl
bucket       = "tfstate-<account_id>-<region>"
key          = "team-bucket-access/<env>/terraform.tfstate"
region       = "eu-west-1"
encrypt      = true
use_lockfile = true
```

## Drawbacks of the design

| Drawback | Effect |
|----------|--------|
| The bootstrap keeps local state | Someone must keep that file, or `terraform import` the bucket again |
| `purge` deletes data for good | Unsafe outside a test environment. A real account should protect the state bucket with `prevent_destroy` and have no purge. |
| `purge` needs `force_destroy` on team buckets | A new module variable that must default to `false` |
| LocalStack keeps nothing after a restart (persistence off here) | Run `bootstrap` again |
| LocalStack is not AWS | It does not prove that encryption or access rules are enforced |

## How we would check it

1. Start an `apply` and leave it at the approval prompt. A second `plan` must fail with "Error acquiring the state lock".
2. Confirm the state object is in the bucket and no local state file is written.
3. Run `purge`, then confirm no buckets or roles are left.

Still to verify: that LocalStack handles the lock file, and that adding the backend through an override file works as expected.
