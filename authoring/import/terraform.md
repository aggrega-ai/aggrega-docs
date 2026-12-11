# Import a Terraform configuration

This walkthrough imports a small Terraform configuration for AWS — a PostgreSQL
instance, a Kinesis data stream, an Amazon SES configuration set and a VPC — and
builds the result as one Terraform root configuration. The import drafts the
Aggregate, the Release and the Manifest: the instance and the stream become
references to the standard library's Components, the configuration set, which no
Component stands for, is drafted from the configuration, the VPC is left to you,
and the values the configuration states in a form a Release can take are carried
over. Every file and every block of output below comes from a real run; the
configuration and each stage of the walkthrough are in the
[import-terraform](../../language-reference/examples/import-terraform/README.md)
example, where a check script runs the import again, compares what it writes,
what it prints and the blocks this page quotes with the files kept there, and
validates and builds the drafted Release. The excerpts under
[A module the catalog maps](#a-module-the-catalog-maps) and later headings come
from separate runs the check script does not repeat.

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
declares a VPC, a PostgreSQL instance as an `aws_db_instance` resource, a
Kinesis data stream, and a configuration set for Amazon SES. The instance is
placed in a DB subnet group that already exists:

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

resource "aws_db_instance" "orders" {
  identifier                  = "orders-${var.environment}"
  engine                      = "postgres"
  engine_version              = "16"
  instance_class              = "db.t4g.micro"
  allocated_storage           = 20
  db_name                     = "orders"
  username                    = "orders"
  manage_master_user_password = true
  db_subnet_group_name        = "orders-private"
}

resource "aws_kinesis_stream" "events" {
  name             = "order-events"
  shard_count      = 1
  retention_period = 48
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
beside them, and reads no provider and no state: a value Terraform computes while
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
mapped aws_db_instance.orders (aws_db_instance) to core/datastore/postgres as a reference, HIGH at 0.9
mapped aws_kinesis_stream.events (aws_kinesis_stream) to core/messaging/kinesis-data-streams as a reference, HIGH at 0.8675
mapped aws_ses_configuration_set.mail (aws_ses_configuration_set) to imported/component/aws-ses-configuration-set as a draft, NONE at 0.1
made no choice for aws_vpc.main (aws_vpc)
Pull complete: <workspace>/release.lock (entities=10, source_artifacts=0, external_inputs=0)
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
- **The `mapped` lines** say what each resource became. `aws_db_instance.orders`
  is an instance of the standard library's `core/datastore/postgres`, matched in
  the high tier and referenced, and the stream is an instance of
  `core/messaging/kinesis-data-streams` in the same way. The configuration set
  matches no Component, so it is a draft, with no match. The VPC is a resource the
  import makes no choice for.
- **The pull** is the import fetching what the drafted Release depends on, as
  [`aggrega pull`](../../language-reference/cli/aggrega-pull.md) does, into
  `release.lock`. The Recipes the Manifest names write their resources
  themselves and source nothing from outside the catalog, so `source_artifacts` is
  `0`.

## What the import asks

Nothing here: every value the Components require is in the configuration, so the
import writes no answers file. Where a value is missing, as with a function's
image, the import writes the values it owes into `import-answers.yaml` beside the
configuration, each with its key and an empty answer, lists them, and exits with
status 1; you write each one beside its key and run the import again, and a later
import and `--sync` read the same file.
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
    # The resource aws_db_instance.orders.
    orders:
      type: core/datastore/postgres
      values:
        database: "orders"
        user: "orders"
      features:
        password:
          type: core/generated-secret
    # The resource aws_kinesis_stream.events.
    events:
      type: core/messaging/kinesis-data-streams
    # The resource aws_ses_configuration_set.mail.
    mail:
      type: imported/component/aws-ses-configuration-set
      values:
        name: "orders-mail"
```

The comments at the top say which files the import read, which variables it
carries nowhere, and which resources it left to you. Here `environment` is
carried nowhere: the configuration uses it only inside the instance's
`identifier`, which the draft does not translate. An instance is named after the
resource or the module call, in lower case with hyphens, and the resource
`aws_ses_configuration_set.mail` becomes `mail`. The values a Component takes
from the configuration are `values`: the database `orders` and its user. The
instance also attaches `core/generated-secret` at its `password` slot: the
PostgreSQL Recipe has RDS generate the master password and keep it in AWS Secrets
Manager, and admits no other credential there, so the import declares the
attachment, with no value, and the Manifest maps the type to
`terraform/generated-secret`. The configuration set is a Component of a type the import drafted,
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
    # Properties the source writes and the draft does not place: identifier, manage_master_user_password.
    orders:
      infra:
        engine_version: "16"
        storage:
          size: "20Gi"
        overrides:
          instance_class: "db.t4g.micro"
          subnet_group: "orders-private"
    # Properties the source writes and the draft does not place: name, shard_count, retention_period.
    events: {}
    mail: {}
```

The environment, `development`, is a default the import writes because no
configuration names one. The instance's engine version and storage come across as
the Component's own settings, `engine_version` and `storage.size`; what the
Component has no setting for goes under `infra.overrides`, with the Recipe's key
for it: the instance class and the DB subnet group the configuration names. The
comment above each instance lists the arguments the draft does not place:
`identifier` and `manage_master_user_password` for the instance, and `name`,
`shard_count` and `retention_period` for the stream, so the configuration's
setting is stated, not dropped silently. An argument whose value is not a
constant — a call such as `join(...)`, a conditional or an operation — is not
evaluated: it is named in the same comment, for you to write where the Component
takes it.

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
        orders: terraform/postgres-rds
        events: terraform/kinesis-data-streams
        mail: terraform/aws-ses-configuration-set
    features:
      type:
        core/generated-secret: terraform/generated-secret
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
Build completed: 5 files written to <workspace>/dist
```

The root configuration and the directory of each component are:

```text
dist/terraform/aggrega.modules.tf
dist/terraform/modules/events/
dist/terraform/modules/mail/
dist/terraform/modules/orders/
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

module "events" {
  source = "./modules/events"
}

module "mail" {
  source = "./modules/mail"

  name = "orders-mail"
}

module "orders" {
  source = "./modules/orders"
}
```

The instance's own file, `modules/orders/main.tf`, holds the `aws_db_instance`
the Recipe writes, with the engine, the instance class, the storage and the DB
subnet group from the Release:

```hcl
resource "aws_db_instance" "orders" {
  identifier     = "orders"
  engine         = "postgres"
  engine_version = "16"
  port           = 5432

  ## ── Compute ──────────────────────────────────────────────
  instance_class = "db.t4g.micro"

  ## ── Storage ──────────────────────────────────────────────
  allocated_storage = 20
  storage_type      = "gp3"

  ## ── Database ─────────────────────────────────────────────
  db_name  = "orders"
  username = "orders"

  ## Black-Box: RDS manages the password via Secrets Manager.
  manage_master_user_password = true

  ## ── HA ───────────────────────────────────────────────────
  multi_az = false

  ## ── Backup ───────────────────────────────────────────────
  backup_retention_period = 7

  ## ── Provider-specific overrides ──────────────────────────
  db_subnet_group_name = "orders-private"
}

output "address" {
  value = aws_db_instance.orders.address
}
```

The identifier is the instance's name, `orders`: the draft does not translate
the configuration's `identifier`, so the Recipe's own takes its place.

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
must exist: the DB subnet group `orders-private`.

## A module the catalog maps

A call to a published module that the catalog maps is read as the module's
resources would be: it becomes an instance of the Component the module's Recipe
implements, and the arguments of the call are carried through the Recipe's keys.
A configuration that calls `terraform-aws-modules/rds/aws` and
`terraform-aws-modules/lambda/aws`:

```hcl
module "orders_db" {
  source  = "terraform-aws-modules/rds/aws"
  version = "6.1.0"

  identifier           = "orders-${var.environment}"
  engine               = "postgres"
  engine_version       = "16"
  instance_class       = "db.t4g.micro"
  allocated_storage    = 20
  db_name              = "orders"
  username             = "orders"
  db_subnet_group_name = "orders-private"
}

module "report" {
  source  = "terraform-aws-modules/lambda/aws"
  version = "7.2.0"

  function_name = "orders-report"
  handler       = "index.handler"
  runtime       = "python3.12"

  create_role       = false
  lambda_role       = "arn:aws:iam::123456789012:role/orders-report"
  logging_log_group = "/aws/lambda/orders-report"

  environment_variables = {
    DB_HOST = module.orders_db.db_instance_address
  }
}
```

is mapped as:

```text
mapped module.orders_db (terraform-aws-modules/rds/aws) to core/datastore/postgres as a reference, HIGH at 0.9
mapped module.report (terraform-aws-modules/lambda/aws) to core/compute/function as a reference, HIGH at 0.9
```

and the Manifest names the Recipes that source those modules:

```yaml
        orders-db: terraform/postgres-rds-terraform-aws-modules
        report: terraform/function-lambda
```

The function reads the database's address through a connection, `DB_HOST` taking
the instance's `host` through an `inject` block in place of the reference
`module.orders_db.db_instance_address`. The module's own arguments the Component
has a place for are carried, such as the subnet group, and the ones it has not
are listed in the comment above the instance, as the function's `function_name`,
`handler`, `runtime` and `create_role` are. The function's runtime and image are
owed, so the import writes them into `import-answers.yaml` and exits with status
1 until you answer them. These Recipes source the published modules from their
repositories, so the pull fetches them.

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
import wrote. After the instance's `allocated_storage` changes from `20` to `50`
in `main.tf`, the import says:

```text
changed spec.components.orders.infra.storage.size in release.yaml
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

The import reads `terraform.tfvars` and `terraform.tfvars.json`, and the files
ending in `.auto.tfvars`, for the values of the variables, as Terraform does
without being told which to read. A directory that holds other variable files, such
as `dev.tfvars` and `prod.tfvars`, which Terraform reads only where a command
names one, has no one environment to draft, and the import reads none of them and
says so:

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
  `aws_vpc.main` exists in the configuration for the instance.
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
  instance's identifier and the stream's name, shard count and retention period, so the
  configuration's setting is stated, not dropped silently. Where a Component has a
  place for one, you write it.
- **Expressions that are not constants.** A call, a conditional or an operation is
  not evaluated; the argument is named in the comment and left for you.
- **Files Terraform does not read, and the state.** The import reads no state, no
  provider and nothing under `.terraform/` but the record of the installed
  modules, and it does not read a file Terraform ignores.
