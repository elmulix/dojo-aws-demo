locals {
  nombre = "dojo-preview-pr-${var.pr_number}"
}

# El workflow copia preview/app y src/calc.js a preview/build antes de este paso.
data "archive_file" "app" {
  type        = "zip"
  source_dir  = "${path.module}/../build"
  output_path = "${path.module}/../app.zip"
}

# Logs con retención de 1 día: aunque se olvide algo, no se acumula (FinOps).
resource "aws_cloudwatch_log_group" "app" {
  name              = "/aws/lambda/${local.nombre}"
  retention_in_days = 1
}

resource "aws_lambda_function" "app" {
  function_name    = local.nombre
  role             = var.lambda_role_arn
  runtime          = "nodejs22.x"
  handler          = "index.handler"
  architectures    = ["arm64"] # Graviton: más barato por milisegundo
  memory_size      = 128
  timeout          = 5
  filename         = data.archive_file.app.output_path
  source_code_hash = data.archive_file.app.output_base64sha256

  environment {
    variables = {
      PR_NUMBER   = var.pr_number
      COMMIT_SHA  = var.commit_sha
      BRANCH      = var.branch
      DEPLOYED_AT = var.deployed_at
    }
  }

  tags = {
    PR = var.pr_number
  }

  depends_on = [aws_cloudwatch_log_group.app]
}

# URL pública de la función, sin API Gateway.
resource "aws_lambda_function_url" "app" {
  function_name      = aws_lambda_function.app.function_name
  authorization_type = "NONE"
}

# Permiso 1 de 2: invocar a través de la URL.
resource "aws_lambda_permission" "url" {
  statement_id           = "PublicFunctionUrl"
  action                 = "lambda:InvokeFunctionUrl"
  function_name          = aws_lambda_function.app.function_name
  principal              = "*"
  function_url_auth_type = "NONE"
}

# Permiso 2 de 2: desde octubre de 2025 AWS exige también lambda:InvokeFunction
# para las URLs nuevas. Se limita a llamadas que llegan por la URL
# (condición lambda:InvokedViaFunctionUrl). Se agrega con la CLI de AWS porque
# es el método que documenta AWS; se borra junto con la función.
resource "terraform_data" "invoke_permission" {
  triggers_replace = [aws_lambda_function.app.arn]

  provisioner "local-exec" {
    command = <<-EOT
      aws lambda add-permission \
        --function-name ${aws_lambda_function.app.function_name} \
        --statement-id PublicInvokeViaUrl \
        --action lambda:InvokeFunction \
        --principal "*" \
        --invoked-via-function-url \
        --region ${var.region} || echo "El permiso ya existía"
    EOT
  }
}
