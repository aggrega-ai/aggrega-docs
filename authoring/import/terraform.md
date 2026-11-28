# Import a Terraform configuration

This walkthrough imports a small Terraform configuration for AWS — the published
RDS module declaring a PostgreSQL instance, the published Lambda module declaring
a function that reads the instance's address, an Amazon SES configuration set and
a VPC — and builds the result as one Terraform root configuration. The import
drafts the Aggregate, the Release and the Manifest: the two modules become
references to the standard library's Components, the configuration set, which no
Component stands for, is drafted from the configuration, the VPC is left to you,
and the values the configuration states in a form a Release can take are carried
over. Two values it cannot, the function's runtime and image, it asks you for
once; a few more it leaves, and the page shows which and where. Every file and
every block of output below comes from a real run; the configuration and each
stage of the walkthrough are in the
[import-terraform](../../language-reference/examples/import-terraform/README.md)
example, where a check script runs the import again, compares what it writes,
what it prints and the blocks this page quotes with the files kept there, and
validates and builds the drafted Release.

## Draft the example

You can run this import with the commands on this page, or
[have your AI assistant run it for you](#with-an-ai-assistant).

Write the example into a new folder named after it:

```bash
aggrega draft --example import-terraform
```

It then prints the commands to run next. The first changes into the new folder;
the one after it, below, changes into its `source` folder, which holds what this
page imports and is where the import runs:

```bash
cd import-terraform
```

## The configuration

`main.tf` is a Terraform configuration written in HCL. It requires the AWS
provider and configures it for one region, declares one variable, and then
declares a VPC, a database through the published RDS module, a function through
the published Lambda module, and a configuration set for Amazon SES. The function
reads the database's address through its environment, and the modules are given
the existing subnet group, execution role and log group they would otherwise
create:

<!-- quotes: source/orders/main.tf -->
```hcl
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.40"
    }
  }
}

provider "aws" {
  region = "eu-west-1"
}

variable "environment" {
  type        = string
  description = "The environment the order service runs in."
}

resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"
}

module "orders_db" {
  source  = "terraform-aws-modules/rds/aws"
  version = "6.1.0"

  identifier        = "orders-${var.environment}"
  engine            = "postgres"
  engine_version    = "16"
  instance_class    = "db.t4g.micro"
  allocated_storage = 20
  db_name           = "orders"
  username          = "orders"

  db_subnet_group_name = "orders-private"
}

module "report" {
  source  = "terraform-aws-modules/lambda/aws"
  version = "7.2.0"

  function_name = "orders-report"
  handler       = "index.handler"
  runtime       = "python3.12"

  create_role = false
  lambda_role = "arn:aws:iam::123456789012:role/orders-report"

  logging_log_group = "/aws/lambda/orders-report"

  environment_variables = {
    DB_HOST = module.orders_db.db_instance_address
  }
}

resource "aws_ses_configuration_set" "mail" {
  name = "orders-mail"
}
```

The variable's value comes from `terraform.tfvars`, beside the configuration:

<!-- quotes: source/orders/terraform.tfvars -->
```hcl
environment = "dev"
```

and `.terraform.lock.hcl`, the dependency lock file Terraform writes, records the
version of the AWS provider the configuration was last initialised with:

<!-- quotes: source/orders/.terraform.lock.hcl -->
```hcl
provider "registry.terraform.io/hashicorp/aws" {
  version     = "5.40.0"
  constraints = "~> 5.40"
}
```

The lock file in the example is written by hand and holds no hashes, which the
file Terraform writes does; the import reads the provider's version and constraint
from it and nothing else. The configuration sits in the folder `orders`, and an
`.aggrega-config.yaml` beside that folder makes the directory a workspace, so the
import writes its drafts there:

<!-- quotes: source/.aggrega-config.yaml -->
```yaml
# The workspace key marks this directory as the workspace root, so an import run
# here writes its drafts beside the orders folder.
workspace: {}
# The registry the importer is fetched from the first time an import needs it.
default_registry: hub.aggrega.ai
# Each drafted Recipe that sources a module of its own is pinned when the import pulls it.
pin_sources_at_pull: true
```

The `pin_sources_at_pull` key is there for the configuration set. The Recipe the
import drafts for it holds a module of its own beside it, and a pull admits a
Recipe like that only once `aggrega pin` has recorded the module's digest;
with the key set, the import's pull records it. Without the key, the import
writes its drafts and then stops at the pull, naming `aggrega pin` and the Recipe
to run it on.

The import recognises a configuration by its files: a `.tf` file that holds a
block Terraform reads, a `.tf.json` file that holds resources or module calls, a
variable file, or a lock file. It reads the files of the directory it is given
and the local modules they call, reads the variable files and the lock file
beside them, and reads no provider and no state file: a value Terraform computes while
it applies, such as the address of the database, is carried as the reference that
computes it, never looked up.

Change into `source`:

```bash
cd source
```

## Run the import

Name the folder holding the configuration:

<!-- quotes: import-command -->
```bash
aggrega import orders
```

No `--target` is named. The importer declares `terraform` as its default target,
since the standard library's Recipes for Terraform bind to it, and the import
drafts a Manifest for it; an import that names a target, with `--target`, drafts
for that one instead, and the Manifest maps each Component to the Recipe of that
target. The record the import writes beside its drafts keeps the target, and
`--sync` reuses it.

On standard output it lists what it wrote:

<!-- quotes: draft/stdout.txt -->
```text
wrote aggregate.yaml
wrote release.yaml
wrote manifest.yaml
wrote catalog/component/imported/component/aws-ses-configuration-set/0.1.0/component.yaml
wrote catalog/recipe/terraform/aws-ses-configuration-set/0.1.0/recipe.yaml
wrote catalog/recipe/terraform/aws-ses-configuration-set/0.1.0/module/main.tf.json
wrote .aggrega-import.json
```

On standard error, with `<workspace>` standing for the folder you ran it in:

<!-- quotes: draft/import.txt -->
```text
[… omitted: a warning that the importer runs unverified, printed where its module is read from beside its Plugin entity in a catalog folder rather than fetched]
read as the terraform format, with drafted paths relative to <workspace>
info: the drafts are for the target "terraform", the importer's declared default; an import naming a target drafts for that one
[… omitted: the warning that the provider's region is not carried, the info line saying the configuration set is drafted from the source, and the warning that the VPC is left to the operator, each of which the next sections come to]
mapped aws_ses_configuration_set.mail (aws_ses_configuration_set) to imported/component/aws-ses-configuration-set as a draft, NONE at 0.1
made no choice for aws_vpc.main (aws_vpc)
mapped module.orders_db (terraform-aws-modules/rds/aws) to core/datastore/postgres as a reference, HIGH at 0.9
mapped module.report (terraform-aws-modules/lambda/aws) to core/compute/function as a reference, HIGH at 0.9
Pull complete: <workspace>/release.lock (entities=8, source_artifacts=2, external_inputs=0)
```

- **The `warn` lines**, which the output above leaves out, say two things. The
  `provider` block sets `region`, which the draft does not carry: a provider's
  settings belong where Terraform runs, so you set the region in the environment
  the built configuration is applied from, as [Deploy it](#deploy-it) shows. And
  the configuration creates a VPC, which the draft leaves to you, as
  [What the draft leaves to you](#what-the-draft-leaves-to-you) describes. A
  provider setting that a Recipe takes is carried instead of reported: a Google
  `project` is, as [Other providers](#other-providers) shows.
- **The `info` lines** state what the importer decided without a question. The
  first says the drafts are for `terraform`. The second says the configuration
  set is drafted from the configuration, as a Component and a Recipe of its own,
  and that the import can instead draft one from the vendor's description of the
  type, with `--format terraform-schema`, as
  [Deploy a service the catalog does not have](resource-schemas.md) describes.
- **The `mapped` lines** say what each resource and module call became. The
  `orders_db` module call is an instance of the standard library's
  `core/datastore/postgres`, matched in the high tier and referenced, and the
  `report` module call is an instance of `core/compute/function` in the same
  way. The configuration set matches no Component, so it is a draft, with no
  match. The VPC is a resource the import makes no choice for.
- **The pull** is the import fetching what the drafted Release depends on, as
  [`aggrega pull`](../../language-reference/cli/aggrega-pull.md) does, into
  `release.lock`. The two Recipes that run the published modules source them
  from their repositories, so `source_artifacts` is `2` and the pull reaches
  `github.com` as well as the catalog.

## Answer what the import owes

Two values the configuration does not give a place in a Release are owed: the
function's runtime, which the Component requires and the Lambda module's
`runtime` argument is not translated into, and the image the function runs. Where
nothing can answer a question, the import writes the values it owes into
`import-answers.yaml`, beside the configuration, each with its key and an empty
answer, lists them, and exits with status 1. Importing the configuration without
that file says, after the lines above:

```text
warn: aggregate.yaml: spec.components.report.values.runtime is still empty: Left for the author, since the source does not give it: values.runtime, which its Component core/compute/function requires.
warn: release.yaml: spec.components.report.infra.image is still empty: Container image serving the function. On AWS Lambda it is an image in Amazon ECR, in the function's Region, that implements Lambda's runtime API.
2 values the drafts leave empty are still owed, listed in the answers file <workspace>/orders/import-answers.yaml: write each beside its key there, then run the import again
```

The example keeps the file with both answered, an image address that is a
placeholder for the image you build and push:

<!-- quotes: source/orders/import-answers.yaml -->
```yaml
# Values the import could not draft from the source, keyed by the drafted file and the key path inside
# it. Write each one beside its key; an import of the same source, and a sync, read them from here and
# ask nothing. A secret is never written here: its key asks where the secret comes from — a variable
# name, ${NAME}, or the name of a Kubernetes Secret.
aggregate.yaml:
  # Left for the author, since the source does not give it: values.runtime, which its Component
  # core/compute/function requires.
  spec.components.report.values.runtime: "python3.12"
release.yaml:
  # Container image serving the function. On AWS Lambda it is an image in Amazon ECR, in the function's
  # Region, that implements Lambda's runtime API.
  spec.components.report.infra.image: "123456789012.dkr.ecr.eu-west-1.amazonaws.com/orders-report:1.0.0"
```

The import reads the file, writes both answers into the drafts, and goes on to
pull; the run quoted above is that run. A later import and `--sync` read the same
file, so the answers are given once.
[The import answers file](../../language-reference/import-answers.md) describes
it in full.

## What it writes

The Aggregate, the Release and the Manifest are named `imported/orders`, after
the folder the import read, under the namespace the importer's `target_namespace`
setting sets, `imported` unless you set another
([Settings](../../language-reference/plugins/core-importers.md#settings)).

`aggregate.yaml` — one entry per resource and module call:

<!-- quotes: draft/aggregate.yaml -->
```yaml
# Sources read: main.tf, terraform.tfvars, .terraform.lock.hcl.
# Parameters the draft carries nowhere: environment.
# Substrate the source creates, left to the operator: aws_vpc.main (aws_vpc).
apiVersion: aggrega.ai/v1beta1
kind: Aggregate
metadata:
  name: imported/orders
  version: 0.1.0
  description: Draft Aggregate imported from a source in the terraform format.
spec:
  components:
    # The resource aws_ses_configuration_set.mail.
    mail:
      type: imported/component/aws-ses-configuration-set
      values:
        name: "orders-mail"
    # The resource module.orders_db.
    orders-db:
      type: core/datastore/postgres
      values:
        database: "orders"
        user: "orders"
    # The resource module.report.
    report:
      type: core/compute/function
      values:
        # Left for the author, since the source does not give it: values.runtime, which its Component core/compute/function requires.
        runtime: "python3.12"
      uses:
        orders-db:
          orders-db:
            target: orders-db
            inject:
              env:
                - in: "DB_HOST"
                  from: host
```

The comments at the top say which files the import read, which variables it
carries nowhere, and which resources it left to you. Here `environment` is
carried nowhere: the configuration uses it only inside the database's
`identifier`, which the draft does not translate. An instance is named after the
resource or the module call, in lower case with hyphens, `orders_db` to
`orders-db`, and the resource `aws_ses_configuration_set.mail` becomes `mail`.
The values a Component takes from the configuration are `values`: the database
`orders` and its user. The function reads the database's address through a
connection: `DB_HOST` takes the instance's `host` through an `inject` block, in
place of the reference `module.orders_db.db_instance_address`. The configuration
set is a Component of a type the import drafted,
`imported/component/aws-ses-configuration-set`.

`release.yaml` — the environment, each instance's settings:

<!-- quotes: draft/release.yaml -->
```yaml
apiVersion: aggrega.ai/v1beta1
kind: Release
metadata:
  name: imported/orders
  # environment is a drafted default, since no source names the environment this Release deploys to; change it to name the one it deploys to.
  environment: development
  version: 0.1.0
  description: Draft Release imported from a source in the terraform format.
spec:
  aggregate: imported/orders
  manifest: imported/orders
  components:
    mail: {}
    # Module parameters the source sets and the draft does not translate: identifier.
    orders-db:
      infra:
        engine_version: "16"
        storage:
          size: "20Gi"
        overrides:
          instance_class: "db.t4g.micro"
          subnet_group: "orders-private"
    # Module parameters the source sets and the draft does not translate: function_name, handler, runtime, create_role.
    report:
      infra:
        overrides:
          lambda_role: "arn:aws:iam::123456789012:role/orders-report"
          logging_log_group: "/aws/lambda/orders-report"
        # Left for the Release, since the source cannot supply it: infra.image, the container image in Amazon ECR the function runs, which the Recipe requires and the source names none of
        image: "123456789012.dkr.ecr.eu-west-1.amazonaws.com/orders-report:1.0.0"
```

The environment, `development`, is a default the import writes because no
configuration names one. The database's engine version and storage come across as
the Component's own settings, `engine_version` and `storage.size`; what the
Component has no setting for goes under `infra.overrides` with the module's own
argument name: the instance class and the subnet group the configuration names.
The function's entry holds the execution role and the log group under
`infra.overrides` the same way, and the image from the answers file. The comment
above each instance lists the module arguments the draft does not translate:
`identifier` for the database, and `function_name`, `handler`, `runtime` and
`create_role` for the function, so the configuration's setting is stated, not
dropped silently. An argument whose value is not a constant — a call such as
`join(...)`, a conditional or an operation — is not evaluated: it is named in the
same comment, for you to write where the Component takes it.

`manifest.yaml` — the Recipe each instance is realized with on `terraform`:

<!-- quotes: draft/manifest.yaml -->
```yaml
apiVersion: aggrega.ai/v1beta1
kind: Manifest
metadata:
  name: imported/orders
  version: 0.1.0
spec:
  mappings:
    components:
      type: {}
      name:
        mail: terraform/aws-ses-configuration-set
        orders-db: terraform/postgres-rds-terraform-aws-modules
        report: terraform/function-lambda
```

The configuration set has no Component of the standard library, so the import
drafts one with a Recipe under the workspace's `catalog` folder. The Component
declares the `name` the configuration gives the resource and an `overrides`
object for every other argument it writes, under the vendor's own names; the
Recipe `aws-ses-configuration-set` declares the resource as a Terraform module
beside it, in `module/main.tf.json`. The drafts are plain files for you to read
and edit:

<!-- quotes: draft/catalog/component/imported/component/aws-ses-configuration-set/0.1.0/component.yaml -->
```yaml
apiVersion: aggrega.ai/v1beta1
kind: Component
metadata:
  name: imported/component/aws-ses-configuration-set
  version: 0.1.0
  description: Draft Component of the resource type aws_ses_configuration_set, imported from a source in the terraform format.
  labels:
    component.aggrega.ai/type: resource
    component.aggrega.ai/hosting: managed
spec:
  schema:
    values:
      type: object
      properties:
        # identity: the resource's own name or identifier
        # The source writing the resource gives no description of name.
        name:
          type: string
          required: true
      additionalProperties: false
    infra:
      type: object
      properties:
        # override: every writable property no other rule places, each under the vendor's own name
        overrides:
          type: object
          description: "Writable settings of aws_ses_configuration_set, each under the vendor's own name, which the Recipe passes to the resource as written; its header lists the names it reads."
          additionalProperties: true
      additionalProperties: false
    provides:
      type: object
      properties:
        # read back: published under provides
        # The source writing the resource gives no description of id.
        id: { type: string }
      additionalProperties: false
```

The Recipe requires the AWS provider at the constraint the lock file records,
`~> 5.40`; with no lock file the import has no version for it, warns, and the
module requires the provider with no constraint, for you to set before running
`aggrega pin` on the Recipe.

`release.lock` records the catalog entities the Release resolved to, by digest;
`.aggrega-import.json` is the record of what the import wrote, which a later
`aggrega import --sync` reads.

## Validate

```bash
aggrega validate --release release.yaml
```

The drafted Release validates as it stands:

```text
release dependency validation passed: release.yaml (schema-pillar + dependency pillars)
```

A refusal names what to change and where, in the document you change.

## Build

```bash
aggrega build --release release.yaml --auto-pull
```

The build ends:

```text
Build completed: 365 files written to <workspace>/dist
```

Most of the files are the two published modules, which the build copies into the
output as they are published. The root configuration and the directory of each
component are:

```text
dist/terraform/aggrega.modules.tf
dist/terraform/modules/mail/
dist/terraform/modules/orders-db/
dist/terraform/modules/report/
```

## Read the root module

`aggrega.modules.tf` declares each component as a `module` block whose `source`
is the component's directory under `modules/`, so one Terraform configuration
holds the whole Release and one `terraform plan` sees all of it. It writes no
`provider` block:

```hcl
# Root configuration for this boundary. Each component rendered here is one
# module block below, and the directory that block points at holds that
# component's own files. One configuration means one dependency graph, which is
# what lets a reference or a depends_on reach from one component to another.

module "mail" {
  source = "./modules/mail"

  name = "orders-mail"
}

module "orders-db" {
  source = "./modules/orders-db"

  allocated_storage           = 20
  backup_retention_period     = 7
  create_db_subnet_group      = false
  db_name                     = "orders"
  db_subnet_group_name        = "orders-private"
  engine                      = "postgres"
  engine_version              = "16"
  family                      = "postgres16"
  identifier                  = "orders-db"
  instance_class              = "db.t4g.micro"
  manage_master_user_password = true
  multi_az                    = false
  port                        = "5432"
  skip_final_snapshot         = false
  storage_type                = "gp3"
  username                    = "orders"
}

module "report" {
  source = "./modules/report"

  create_package                    = false
  create_role                       = false
  environment_variables             = {"DB_HOST":"${module.orders-db.db_instance_address}","FUNCTION_RUNTIME":"python3.12"}
  function_name                     = "report"
  ignore_source_code_hash           = true
  image_uri                         = "123456789012.dkr.ecr.eu-west-1.amazonaws.com/orders-report:1.0.0"
  lambda_role                       = "arn:aws:iam::123456789012:role/orders-report"
  logging_log_group                 = "/aws/lambda/orders-report"
  memory_size                       = 128
  package_type                      = "Image"
  reserved_concurrent_executions    = 5
  use_existing_cloudwatch_log_group = true
}
```

The database's arguments come from the Component's settings and from the Recipe's
own: the instance class and the subnet group the configuration named,
`create_db_subnet_group = false` because the group already exists, the
engine, and the identifier the Recipe derives from the instance's name,
`orders-db`. The function reads the database's address as
`${module.orders-db.db_instance_address}`, which Terraform resolves when it
applies, and takes the answers as `image_uri`, `lambda_role` and
`logging_log_group`. The arguments the draft does not translate, `function_name`
among them, take the Recipe's values, not the configuration's: `report`, not
`orders-report`.

## Deploy it

The build runs nothing against AWS: the commands are yours. With your AWS
credentials and the region set in your environment, as `AWS_REGION`, initialise
and plan the root configuration:

```bash
cd dist/terraform
terraform init
terraform plan
```

`terraform plan` reads and plans without changing anything; `terraform apply`
creates what it planned. The [Terraform provider](../../language-reference/providers/terraform.md)
page sets out how the root configuration is laid out, where a provider is
configured and what the provider does and does not run. Before the configuration
applies, the resources the Release names but the configuration does not create
must exist: the subnet group `orders-private`, the execution role and the log
group.

## Other providers

The same import reads a configuration for Azure or Google Cloud. A Google
provider's `project` is carried where a Recipe takes it:

```hcl
provider "google" {
  project = "orders-prod-1234"
  region  = "europe-west1"
}

resource "google_storage_bucket" "exports" {
  name     = "orders-exports-1234"
  location = "EU"
}
```

The bucket maps to `core/storage/gcs`, and its entry in the Release carries the
`location` and the project:

```yaml
    exports:
      infra:
        location: "EU"
        overrides:
          project_id: "orders-prod-1234"
```

The `region` the `provider` block sets is reported, with a `warn` line, because
the bucket's Recipe takes no region. On Azure, a service refers to its resource
group by a reference:

```hcl
resource "azurerm_resource_group" "main" {
  name     = "orders"
  location = "westeurope"
}

resource "azurerm_servicebus_namespace" "bus" {
  name                = "orders-bus"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  sku                 = "Standard"
}
```

The resource group is the operator's, so the import drafts nothing for it, and the
namespace's entry in the Release holds an empty pointer for each place it was
referred to, each with a comment naming the resource and saying to write its
literal identifier:

```yaml
    bus:
      infra:
        overrides:
          # Left for the Release, since the source cannot supply it: infra.overrides.resource_group_name, the pointer to the resource azurerm_resource_group.main (azurerm_resource_group), which the draft leaves to the operator; the catalog Recipe takes the resource's literal identifier: write it
          resource_group_name: ""
```

## With an AI assistant

An AI assistant [set up with Aggrega's tools](../../ai-assistants/set-up.md)
can do the same: paste this prompt into it.

<!-- copyable -->

> Use the Aggrega tools only, and create no folder yourself. If the Workspace folder holds no `import-terraform` folder yet, call the `draft` tool once with `example` set to `import-terraform` and no `dir`: it writes the example into a new `import-terraform` folder. Then call the `import` tool with `workspace_root` set to `import-terraform/source` and `source` set to `orders`: it writes its drafts into `import-terraform/source` and pulls what they need. Then call the `build` tool with `workspace_root` set to `import-terraform/source`, `release` set to `release.yaml`, `auto_pull` set to true and `write` set to true. Tell me which files the build wrote; they are under `import-terraform/source/dist/`.

## Open it in VS Code

With the
[Aggrega extension for Visual Studio Code](../editor/install.md#installing-the-extension)
installed, open the folder `import-terraform/source` in VS Code, where the import
wrote its drafts. The folder holds one Release, the drafted `release.yaml`, so the
editor selects it for you, and it checks the drafts against that Release as you
edit them, marking what it finds in the file and in the Problems panel.
**Aggrega: Show topology graph**, in the Command Palette,
draws the Release's components and the connections between them. **Aggrega: Build**,
**Aggrega: Preview build** and **Aggrega: Pull** act on the same Release, and each
is also a button on the **Commands** panel of the **Aggrega** view in the activity
bar; Build writes its files into the folder's `dist/`.
[Use Aggrega in Visual Studio Code](../editor/README.md) covers the rest.

## When the configuration changes

Keep `.aggrega-import.json` beside the drafts, and after the configuration changes
run:

```bash
aggrega import orders --sync
```

It reads the target the record keeps, `terraform`, and changes only what the
import wrote. After the database's `allocated_storage` changes from `20` to `50`
in `main.tf`, the import says:

```text
changed spec.components.orders-db.infra.storage.size in release.yaml
```

and writes `release.yaml` with that one line changed; the values you wrote beside
it stay as they are. A part the source left alone stays as it is on disk, edited
or not; where the source changed a part you edited, it stops, names the part, and
writes nothing, for you to reconcile by hand.
[aggrega import](../../language-reference/cli/aggrega-import.md) describes the
rules and every flag in full.

## Resources that repeat or are optional

A resource written with a literal `count` or `for_each` is expanded into one
instance for each element, named after the resource and the key or index. A
`count` that is a conditional on a boolean variable becomes `active` on the
instance, driven by a parameter of the Aggregate with the variable's default:

```hcl
variable "enable_cache" {
  type    = bool
  default = true
}

resource "aws_sqs_queue" "jobs" {
  for_each = toset(["billing", "shipping"])
  name     = "orders-${each.key}"
}

resource "aws_elasticache_cluster" "cache" {
  count           = var.enable_cache ? 1 : 0
  cluster_id      = "orders-cache"
  engine          = "memcached"
  node_type       = "cache.t4g.micro"
  num_cache_nodes = 1
}
```

```yaml
  parameters:
    enable_cache:
      type: boolean
      default: true
  components:
    # The resource aws_elasticache_cluster.cache-0.
    # Terraform addresses it as "aws_elasticache_cluster.cache[0]".
    cache-0:
      type: core/datastore/memcached
      active: "{{ .parameters.enable_cache }}"
    # The resource aws_sqs_queue.jobs-billing.
    # Terraform addresses it as "aws_sqs_queue.jobs[\"billing\"]".
    jobs-billing:
      type: core/messaging/sqs
    # The resource aws_sqs_queue.jobs-shipping.
    # Terraform addresses it as "aws_sqs_queue.jobs[\"shipping\"]".
    jobs-shipping:
      type: core/messaging/sqs
```

## Variable files

The import reads the variable files Terraform reads when it applies a directory,
in the order Terraform reads them: `terraform.tfvars`, `terraform.tfvars.json`,
then each file ending in `.auto.tfvars` or `.auto.tfvars.json`, in name order, a
later file's value winning. Where the directory also holds exactly one other
`*.tfvars` file, it is read last, as a command naming it would read it. Where it
holds several, which Terraform reads only where a command names one, the import
has no one environment to draft, reads none of them, and says so:

```text
warn: the root module's directory holds several variable files Terraform reads only where a command names one, dev.tfvars, prod.tfvars, and the import reads none of them, as one import drafts one Release for one environment: leave beside the configuration only the one whose values the Release takes, or rename it to end in .auto.tfvars
```

## Environments in directories of their own

A repository that keeps one directory for each environment, each calling the
modules the environments share, is imported from the directory above them:

```text
infra/
  envs/
    dev/main.tf
    prod/main.tf
  modules/
    db/main.tf
```

The import is given every file beneath the directory it is named, and reads only
the root module and the local modules the root calls. With two roots and no
setting, it stops and names them:

```text
halt: the sources envs/dev/, envs/prod/ are each linked by no other source, and the root setting names none of them: set root to the path of the one to start from
```

The `root` setting names the directory of the environment to import, relative to
the directory the import is named, in the importer's entry of the workspace
configuration. `aggrega plugin add importer terraform` writes the entry, with the
`uri` naming the importer by its identity and the version of the compiler you
run ([Which importer turns a source into drafts](../../language-reference/cli/configuration.md#which-importer-turns-a-source-into-drafts));
add the setting under it:

```yaml
plugins:
  importer:
    - uri: importer/terraform:<version>
      with:
        settings:
          root: envs/prod
```

With `root` set, `aggrega import infra` reads `envs/prod/main.tf` and the module
it calls, `modules/db/main.tf`, and names the other environment in the comment at
the top of the Aggregate:

```yaml
# Sources read: envs/prod/main.tf, modules/db/main.tf.
# Not read: envs/dev/.
```

An override file — `override.tf`, `*_override.tf` and their `.json` forms — is
named and not merged. Terraform merges an override file's blocks into the blocks
of the same address, which the import cannot do, so it reads the other files as
they are and says which it left:

```yaml
# Sources read: envs/dev/main.tf, modules/db/main.tf.
# Not read: "envs/dev/override.tf (an override file, whose blocks Terraform merges into the blocks of the same address, which the import cannot do)", envs/prod/.
```

A local module outside the directory the import is named is not read: the import
never opens a file outside the directory it was given. It warns, naming the call
and the path, and drafts nothing for the module's resources:

```text
warn: the module call module.q at main.tf:1 reads the local module ../shared, which lies outside the imported directory, so it is not read: no resource of it is drafted, and each of its outputs the configuration reads is left for the author; import the directory holding both the root module and ../shared
```

Name the directory holding both and the next import reads it. Another
environment is another import: set `root` to its directory and give the import an
output directory of its own, with `--output-dir`, so the drafts of the two do not
meet:

```bash
aggrega import infra --output-dir prod
```

## A module the catalog does not hold

A published module the catalog maps is a reference to its Component, with the
Recipe that sources the same module. One it does not map is kept whole: the import
drafts a Component and a Recipe that source the same module, and the pull
proves the source resolves. For the module `terraform-aws-modules/ssm-parameter/aws`
at `1.1.1`, which no Component stands for, the Recipe holds:

```yaml
  source:
    kind: git-repository
    url: https://github.com/terraform-aws-modules/terraform-aws-ssm-parameter.git
    ref: v1.1.1
```

The address of a module on the public registry gives the repository its files are
in, and the version gives the tag, written with a `v` before it. The version is
the one the call names, or, where the call names a range, the one
`.terraform/modules/modules.json` records for the module `terraform init`
installed. A module on a private registry, such as `app.terraform.io/acme/queue/aws`,
has no address the import can derive, so it leaves the Recipe's `spec.source.url`
empty and warns:

```text
warn: the source of the module app.terraform.io/acme/queue/aws is not read, so the drafted Recipe leaves spec.source.url empty and does not validate until it is written: set spec.source.url to the address the module's files are fetched from
```

Write the address the module's files are fetched from, and run `aggrega pull`.

## When a name is taken

A resource the draft makes a Component of takes the name the import chooses for
it, from its type: `imported/component/aws-ses-configuration-set` for the
configuration set. Where a Component of that name already exists in a catalog
folder of the workspace or in the hub, and this import did not draft it, the
import does not write over it and does not guess. It holds the resource back,
neither drafting nor referencing it, and warns. Importing the example a second
time into another folder of the same workspace, with `--output-dir second`, after
the first import wrote the Component into the workspace's `catalog` folder, says:

```text
warn: aws_ses_configuration_set.mail (aws_ses_configuration_set) is held back: the catalog holds the Component imported/component/aws-ses-configuration-set a draft of it takes, which this import did not draft, so the resource is neither drafted nor referenced; imported/component/aws-ses-configuration-set carries no component.aggrega.ai/category label, and the importer kit references the Component a mapping names only where that label matches the mapping's category: label it in the catalog; to reference it, write in the importer's settings the entry {"mapping_overrides":{"terraform":{"aws_ses_configuration_set":{"component":"imported/component/aws-ses-configuration-set","traits":{"component.aggrega.ai/hosting":"managed","component.aggrega.ai/type":"resource"},"vendor":"set"}}}}, then fill the instance's infra in the Release
```

The Component the first import drafted carries no `component.aggrega.ai/category`
label, so the warning asks for one first. Add the label to the Component in the
catalog, `component.aggrega.ai/category: component`, and the next import prints
the entry again with `"category":"component"` in it. The `mapping_overrides`
setting of the importer's entry, keyed by the format, `terraform`, and then by the
resource type, maps the type to the Component that exists
([Settings](../../language-reference/plugins/core-importers.md#settings)):

```yaml
plugins:
  importer:
    - uri: importer/terraform:<version>
      with:
        settings:
          mapping_overrides:
            terraform:
              aws_ses_configuration_set:
                component: imported/component/aws-ses-configuration-set
                category: component
                traits:
                  component.aggrega.ai/hosting: managed
                  component.aggrega.ai/type: resource
                vendor: set
```

With it, the next import references the Component: `mail` is mapped as a
reference, and the Release holds its entry for you to fill as the Component
declares.

## What the draft leaves to you

The import drafts what the configuration states and what your catalog determines,
and says where it stopped. For a configuration it leaves these:

- **The substrate the configuration creates to serve others.** The VPC
  `aws_vpc.main` exists in the configuration for the database and the function.
  The draft creates no network: a Recipe of the catalog takes a network, its
  subnets and its firewall rules by their IDs or names under `infra.overrides`,
  and the network is yours. The same holds for the other resources of that kind,
  such as subnets, IAM roles and clusters. The `warn` line names each resource,
  and the pointers that referred to one are empty keys in the Release, each with a
  comment naming it. Where the Release deploys, the network exists already.
- **Provider settings.** The region of the AWS provider, the `features` block of
  the Azure provider and the other settings a Recipe does not take are reported
  with a `warn` line, and the built configuration writes no `provider` block: you
  set them where Terraform runs, in the environment or in a file of your own beside
  the root configuration.
- **Values the draft does not place.** Each instance's comment lists the module
  arguments and resource arguments the draft does not place, among them here the
  database's identifier and the function's name, handler and runtime, so the
  configuration's setting is stated, not dropped silently. Where a Component has a
  place for one, you write it.
- **Expressions that are not constants.** A call, a conditional or an operation is
  not evaluated; the argument is named in the comment and left for you.
- **What Terraform does not read.** The import reads nothing under `.terraform/`
  but the record of the installed modules, and no file Terraform ignores: a name
  starting with a dot, ending in a tilde, or starting and ending with a hash
  sign.
