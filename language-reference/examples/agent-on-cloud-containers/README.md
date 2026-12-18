---
example:
  level: advanced
  tier: advanced
  position: 47
  products: [core/ai-agent/langgraph, core/ai-model/openai, core/datastore/postgres]
  shows: [cloud-infrastructure, connections, credentials]
---

# An agent with its model and database on Cloud Run

A LangGraph agent, authored once as developer intent and built to a Terraform
configuration for Google Cloud: the agent runs as a Cloud Run worker pool, it
reaches OpenAI through the hosted API's reference, and it checkpoints its runs
into a Cloud SQL for PostgreSQL instance. Both credentials the agent presents,
the OpenAI key and the database password, are read by Cloud Run from Secret
Manager, so neither is written into a file the build produces or into the
Terraform state. For the database and a server on the same cloud, see
[Terraform Cloud Run and Cloud SQL](../terraform-cloud-run-cloud-sql/README.md).

The build needs no Google Cloud account and makes no call to Google Cloud or to
OpenAI. It writes the Terraform files; planning or applying them is a separate
step, run with your own credentials.

## Files

- `aggregate.yaml` — developer intent: a `model` of type
  `core/ai-model/openai`, a `db` database of type `core/datastore/postgres`,
  and an `agent` of type `core/ai-agent/langgraph` that uses both. The agent's
  `model` connection and its `checkpointer_db` connection each attach a
  `core/referenced-secret` as the `credential` slot those sockets declare; the
  Aggregate names no secret. Nothing about Google Cloud lives here.
- `release.yaml` — operator values for the `infra` boundary: the database's
  engine version and disk, the agent's image, and, under `overrides`, the
  Google Cloud project, region, VPC network and service account. Under each
  connection's `credential` it names the Secret Manager secret version holding
  the key or the password. Every project-specific value is a placeholder
  (`example-project`, `example-network`, `openai-api-key`,
  `agent-db-password`); replace each with your own.
- `manifest.yaml` — binds each component type to a Terraform Recipe, and the
  `core/referenced-secret` Feature to the FeatureRecipe
  `terraform/google-secret-manager-secret`. A FeatureRecipe renders no resource
  of its own: this one publishes the secret version's resource name, and the
  agent's Recipe turns it into a container variable Cloud Run reads from that
  version.
- `.aggrega-config.yaml` — names the hub registry the catalog entities resolve
  from.

## Draft the example

You can build this example with the commands below, or [have your AI assistant build it for you](#with-an-ai-assistant).

Write the example into a new folder named after it:

```sh
aggrega draft --example agent-on-cloud-containers
```

It then prints the commands to run next. The first changes into the new folder:

```sh
cd agent-on-cloud-containers
```

`aggrega draft --example` reads the example from the documentation bundle of
the Aggrega release your `aggrega` is, or of the newest earlier release that
published one. This example is in the bundle of the first release whose
documentation includes it, so a CLI of that release or a later one drafts it; a
CLI of an earlier release reports no such example. See
[`aggrega draft`](../../cli/aggrega-draft.md).

## Build

```bash
aggrega build --release release.yaml --auto-pull
```

`--auto-pull` writes the lockfile a fresh clone lacks during the build. The
boundary's root configuration, `aggrega.modules.tf`, lands in
`dist/infra/terraform/` and declares one `module` block for each component,
`model`, `db` and `agent`, each pointing at a folder under `modules/`.

The build writes these files under `dist/infra/terraform/`:

```text
aggrega.modules.tf
modules/agent/aggrega.provenance.tf
modules/agent/main.tf
modules/agent/service/main.tf
modules/db/README.md
modules/db/aggrega.provenance.tf
modules/db/main.tf
modules/db/metadata.display.yaml
modules/db/metadata.yaml
modules/db/outputs.tf
modules/db/read_replica.tf
modules/db/variables.tf
modules/db/versions.tf
modules/model/main.tf
```

The model's module declares no resource and reaches no provider: it carries
OpenAI's endpoint and the model's name as outputs, and the root configuration
passes the same two values to the agent as `OPENAI_BASE_URL` and
`OPENAI_MODEL`. The database's module, `modules/db/`, is one Cloud SQL instance with a
private address only. The agent's module is one Cloud Run worker pool running
the Release's image as the service account the Release names.

The agent receives, as container variables, `OPENAI_BASE_URL` and
`OPENAI_MODEL` from the model, `LANGGRAPH_CHECKPOINTER_HOST`, `_PORT`, `_USER`
and `_DATABASE` from the database, `LANGGRAPH_GRAPH_ENTRYPOINT` and
`LANGGRAPH_DEFAULT_RECURSION_LIMIT` from its own values, and `OPENAI_API_KEY`
and `LANGGRAPH_CHECKPOINTER_PASSWORD`, each read by Cloud Run from its secret
version when an instance starts.

The root configuration passes the agent its configuration, in `aggrega.modules.tf`:

<!-- quotes: infra/terraform/aggrega.modules.tf -->
```hcl
module "agent" {
  source = "./modules/agent"

  config = {"cpu":"1","environment":{"LANGGRAPH_CHECKPOINTER_DATABASE":"checkpoints","LANGGRAPH_CHECKPOINTER_HOST":"${module.db.private_ip_address}","LANGGRAPH_CHECKPOINTER_PORT":"5432","LANGGRAPH_CHECKPOINTER_USER":"agent","LANGGRAPH_DEFAULT_RECURSION_LIMIT":"25","LANGGRAPH_GRAPH_ENTRYPOINT":"app.graph:graph","OPENAI_BASE_URL":"https://api.openai.com/v1","OPENAI_MODEL":"gpt-4o"},"image":"europe-west1-docker.pkg.dev/example-project/example-repo/agent:1.0.0","location":"europe-west1","manual_instance_count":1,"memory":"1024Mi","name":"agent","network":"projects/example-project/global/networks/example-network","port":8000,"project_id":"example-project","service_account":"agent@example-project.iam.gserviceaccount.com"}
}
```

and `modules/agent/service/main.tf` declares the two secret variables as references to the secret versions, holding no value:

<!-- quotes: infra/terraform/modules/agent/service/main.tf -->
```hcl
env {
  name = "LANGGRAPH_CHECKPOINTER_PASSWORD"
  value_source {
    secret_key_ref {
      secret  = var.config.project_id == "example-project" ? "agent-db-password" : "projects/example-project/secrets/agent-db-password"
      version = "latest"
    }
  }
}

env {
  name = "OPENAI_API_KEY"
  value_source {
    secret_key_ref {
      secret  = var.config.project_id == "example-project" ? "openai-api-key" : "projects/example-project/secrets/openai-api-key"
      version = "latest"
    }
  }
}
```

## What the Release leaves to you

No Recipe here creates the surroundings it places resources in. The project,
the VPC network, the service account, the image and both secrets already exist:

- The network has private services access to Cloud SQL, and the subnet the
  worker pool uses for Direct VPC egress is a `/26` or larger.
- The service account holds the Secret Manager Secret Accessor role on both
  secrets, and the identity applying the configuration may act as it. The build
  grants no role.
- The secret `openai-api-key` holds your OpenAI key.
- The image is an application built around LangGraph that reads the variables
  above and the graph named by `graph_entrypoint`.

## The database password

Cloud SQL creates the user `agent` with a password the database module draws
when the configuration is applied, and Terraform keeps it in its state. Nothing
in the Release hands that value to Secret Manager, so the agent reads the
password from a secret you create, and you make the user's password match it:

1. Create the secret `agent-db-password` and put a password in its first
   version.
2. Plan and apply the configuration, below.
3. Set the user's password to that same value, for example with
   `gcloud sql users set-password agent --instance=<instance> --prompt-for-password`.

Until the second and third steps agree, the agent starts and cannot sign in to
the database. A later `terraform apply` leaves the password you set: the
configuration holds the drawn password in the state and the Cloud SQL API never
returns it, so Terraform finds no difference to correct. It sets the user's
password again only if the instance is replaced.

## Plan and apply

Set your Google Cloud credentials in the environment, as Application Default
Credentials or `GOOGLE_CREDENTIALS`, then run Terraform in the folder holding
the root configuration:

```sh
cd dist/infra/terraform
terraform init
terraform plan
```

`terraform plan` reads and plans without changing anything. `terraform apply`
creates the Cloud SQL instance and the Cloud Run worker pool in your project,
and both are billed by Google Cloud, as are the requests the agent sends to
OpenAI by OpenAI.

## With an AI assistant

An AI assistant [set up with Aggrega's tools](../../../ai-assistants/set-up.md)
can do the same: paste this prompt into it.

<!-- copyable -->

> Use the Aggrega tools only, and create no folder yourself. If the Workspace folder holds no `agent-on-cloud-containers` folder yet, call the `draft` tool once with `example` set to `agent-on-cloud-containers` and no `dir`: it writes the example into a new `agent-on-cloud-containers` folder. Then call the `build` tool with `workspace_root` set to `agent-on-cloud-containers`, `release` set to `release.yaml`, `auto_pull` set to true and `write` set to true. Tell me which files the build wrote; they are under `agent-on-cloud-containers/dist/`.
