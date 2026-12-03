resource "aws_cloudwatch_metric_alarm" "lambda_errors" {
  alarm_name        = "${aws_lambda_function.invoice_api.function_name}-errors"
  alarm_description = "Triggers when the Cloud Invoice Manager Lambda function records one or more errors in a 5-minute period."

  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 1
  metric_name         = "Errors"
  namespace           = "AWS/Lambda"
  period              = 300
  statistic           = "Sum"
  threshold           = 1

  treat_missing_data = "notBreaching"

  dimensions = {
    FunctionName = aws_lambda_function.invoice_api.function_name
  }
}