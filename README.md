# Platform infrastructure

Terraform for the platform's AWS estate, in `eu-west-2`. Work in progress: the network is built,
central logging is started, and the `dev` environment uses what exists so far.

## Layout

| Path | What it is | State |
|---|---|---|
| `modules/network` | VPC with public and private subnets across availability zones | Built, tested |
| `modules/logging` | Central log bucket for the estate | Started: no resources yet |
| `environments/dev` | The `dev` environment, composed from the modules | Network only |

## Conventions

- One module per directory under `modules/`, each with `versions.tf`, `variables.tf`, `main.tf`
  and `outputs.tf`. Modules declare providers in `versions.tf` but never configure them; only
  environments have `provider` blocks.
- Every resource is named from `var.name` and tagged with `var.tags`.
- Every variable and output has a `description`; variables have a `type` and, where the input
  can be wrong, a `validation` block.
- Module tests live in `modules/<name>/tests/*.tftest.hcl` and use `mock_provider "aws"`, so they
  run without AWS credentials. Every behaviour a module promises has a `run` block.

## Checks

The same checks run in CI on every pull request:

```bash
terraform fmt -check -recursive
for dir in modules/*/; do terraform -chdir="$dir" init -backend=false -input=false && terraform -chdir="$dir" validate; done
tflint --init && tflint --recursive
for dir in modules/*/; do [ -d "$dir/tests" ] && terraform -chdir="$dir" test; done
```

The `plan` job then plans `environments/dev` with the CI role. It needs AWS credentials, so it
runs in CI only.
