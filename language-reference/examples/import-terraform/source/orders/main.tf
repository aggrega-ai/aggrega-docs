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
