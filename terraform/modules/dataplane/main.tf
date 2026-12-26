# TODO : porter depuis Udemy-Course/19_Helm_RetailStore_AWS_Dataplane/02_RetailStore_AWS_Dataplane/01_AWS_Data_Plane_terraform-manifests
# AJOUT : PostgreSQL, Redis, Secrets Manager, Pod Identity (SNS/SQS et S3 non créés : le code utilise BullMQ et Supabase)
data "aws_iam_policy_document" "pod_assume" {
  statement {
    actions = ["sts:AssumeRole", "sts:TagSession"]
    principals {
      type        = "Service"
      identifiers = ["pods.eks.amazonaws.com"]
    }
  }
}

locals {
  prefix = "techgear-${var.name}"
  db_url = "postgresql://techgear:${random_password.db.result}@${aws_db_instance.this.address}:5432/techgear?schema=public"

  redis = {
    REDIS_HOST     = var.enable_redis ? aws_elasticache_replication_group.this[0].primary_endpoint_address : ""
    REDIS_PORT     = "6379"
    REDIS_PASSWORD = ""
  }

  # Valeurs initiales. Les CHANGE_ME se remplissent dans la console (Terraform ne les écrase plus).
  seed = {
    identity = merge(local.redis, {
      DATABASE_URL           = local.db_url
      SUPABASE_URL        = "CHANGE_ME"
      SUPABASE_SECRET_KEY = "CHANGE_ME"
      JWT_REFRESH_SECRET     = random_password.jwt_refresh.result
      JWT_ACCESS_EXPIRES_IN  = "15m"
      JWT_REFRESH_EXPIRES_IN = "7d"
      FIREBASE_PROJECT_ID    = "CHANGE_ME"
      FIREBASE_CLIENT_EMAIL  = "CHANGE_ME"
      FIREBASE_PRIVATE_KEY   = "CHANGE_ME"
      CORS_ORIGIN            = "http://CHANGE_ME"
      FRONTEND_URL           = "http://CHANGE_ME"
    })
    catalog = {
      DATABASE_URL        = local.db_url
      SUPABASE_URL        = "CHANGE_ME"
      SUPABASE_SECRET_KEY = "CHANGE_ME"
      CORS_ORIGIN         = "http://CHANGE_ME"
    }
    order = merge(local.redis, {
      DATABASE_URL          = local.db_url
      STRIPE_SECRET_KEY     = "CHANGE_ME"
      STRIPE_WEBHOOK_SECRET = "CHANGE_ME" # AJOUT
      CORS_ORIGIN           = "http://CHANGE_ME"
    })
    notification = merge(local.redis, {
      BREVO_API_KEY       = "CHANGE_ME"
      BREVO_SENDER_NAME   = "TechGear"
      SMTP_FROM           = "CHANGE_ME"
      SUPABASE_URL        = "CHANGE_ME"
      SUPABASE_SECRET_KEY = "CHANGE_ME"
      API_URL             = "http://CHANGE_ME"
    })
  }

  jwt_readers = { identity = ["private", "public"], catalog = ["public"], order = ["public"] }
}

resource "random_password" "db" {
  length  = 32
  special = false
}

resource "random_password" "jwt_refresh" {
  length  = 48
  special = false
}

resource "tls_private_key" "jwt" {
  algorithm = "RSA"
  rsa_bits  = 2048
}

resource "aws_security_group" "data" {
  name   = "${local.prefix}-data"
  vpc_id = var.vpc_id
}

resource "aws_vpc_security_group_ingress_rule" "data" {
  for_each                     = toset(["5432", "6379"])
  security_group_id            = aws_security_group.data.id
  referenced_security_group_id = var.client_security_group_id
  ip_protocol                  = "tcp"
  from_port                    = tonumber(each.key)
  to_port                      = tonumber(each.key)
}

resource "aws_db_subnet_group" "this" {
  name       = local.prefix
  subnet_ids = var.data_subnet_ids
}

# Une seule base partagée tant que le code n'est pas découpé côté données.
resource "aws_db_instance" "this" {
  identifier             = local.prefix
  engine                 = "postgres"
  engine_version         = "17"
  instance_class         = var.db_instance_class
  allocated_storage      = 20
  storage_type           = "gp3"
  storage_encrypted      = true
  db_name                = "techgear"
  username               = "techgear"
  password               = random_password.db.result
  db_subnet_group_name   = aws_db_subnet_group.this.name
  vpc_security_group_ids = [aws_security_group.data.id]
  multi_az               = var.multi_az
  publicly_accessible    = false
  skip_final_snapshot    = var.name != "prod"
  deletion_protection    = var.name == "prod"

  final_snapshot_identifier = var.name == "prod" ? "${local.prefix}-final" : null
}

resource "aws_elasticache_subnet_group" "this" {
  count      = var.enable_redis ? 1 : 0
  name       = local.prefix
  subnet_ids = var.data_subnet_ids
}

resource "aws_elasticache_replication_group" "this" {
  count                      = var.enable_redis ? 1 : 0
  replication_group_id       = local.prefix
  description                = "BullMQ ${var.name}"
  engine                     = "redis"
  engine_version             = "7.1"
  node_type                  = "cache.t3.micro"
  num_cache_clusters         = var.multi_az ? 2 : 1
  automatic_failover_enabled = var.multi_az
  subnet_group_name          = aws_elasticache_subnet_group.this[0].name
  security_group_ids         = [aws_security_group.data.id]
  at_rest_encryption_enabled = true
  # Pas de TLS : le code se connecte avec host/port seulement.
  transit_encryption_enabled = false
}

resource "aws_secretsmanager_secret" "service" {
  for_each                = toset(var.services)
  name                    = "techgear/${var.name}/${each.key}"
  recovery_window_in_days = var.name == "prod" ? 30 : 0
}

resource "aws_secretsmanager_secret_version" "service" {
  for_each      = toset(var.services)
  secret_id     = aws_secretsmanager_secret.service[each.key].id
  secret_string = jsonencode(local.seed[each.key])

  lifecycle {
    ignore_changes = [secret_string]
  }
}

resource "aws_secretsmanager_secret" "jwt" {
  for_each                = toset(["private", "public"])
  name                    = "techgear/${var.name}/jwt-${each.key}"
  recovery_window_in_days = var.name == "prod" ? 30 : 0
}

resource "aws_secretsmanager_secret_version" "jwt" {
  for_each      = aws_secretsmanager_secret.jwt
  secret_id     = each.value.id
  secret_string = each.key == "private" ? tls_private_key.jwt.private_key_pem : tls_private_key.jwt.public_key_pem
}

resource "aws_iam_role" "service" {
  for_each           = toset(var.services)
  name               = "${local.prefix}-${each.key}"
  assume_role_policy = data.aws_iam_policy_document.pod_assume.json
}

resource "aws_iam_role_policy" "secrets" {
  for_each = toset(var.services)
  name     = "read-secrets"
  role     = aws_iam_role.service[each.key].id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = ["secretsmanager:GetSecretValue", "secretsmanager:DescribeSecret"]
      Resource = concat(
        [aws_secretsmanager_secret.service[each.key].arn],
        [for k in lookup(local.jwt_readers, each.key, []) : aws_secretsmanager_secret.jwt[k].arn]
      )
    }]
  })
}

resource "aws_eks_pod_identity_association" "service" {
  for_each        = toset(var.services)
  cluster_name    = var.cluster_name
  namespace       = each.key
  service_account = each.key
  role_arn        = aws_iam_role.service[each.key].arn
}
