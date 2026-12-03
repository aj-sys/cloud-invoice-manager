# Cloud Invoice Manager

A serverless invoice management application built on Amazon Web Services (AWS) using Python, AWS Lambda, API Gateway, DynamoDB, and Amazon S3.

This project demonstrates practical cloud development, Infrastructure as Code (IaC) with Terraform, serverless application deployment, document storage, IAM security configuration, application monitoring, and operational troubleshooting.

**Project status:** Deployed, tested, and monitoring configured  
**Cloud provider:** Amazon Web Services (AWS)  
**AWS region:** `us-east-1`

## Live Demo

[Open Cloud Invoice Manager](http://cloud-invoice-manager-dev-website-881490105230.s3-website-us-east-1.amazonaws.com)

**Demo notice:** The application is hosted using an Amazon S3 static website endpoint, which uses HTTP. It is intended for demonstration purposes and does not include user authentication. Use fictional invoice information only.

## Project Overview

Cloud Invoice Manager provides a web interface for managing invoice records and their supporting documents.

Users can:

- Create and view invoices.
- Search and filter invoice records.
- Edit and delete invoices.
- Upload and download supporting invoice documents.

Invoice metadata is stored in Amazon DynamoDB, while supporting documents are stored in a separate private Amazon S3 bucket.

The Python backend runs on AWS Lambda and is exposed through Amazon API Gateway. Terraform is used to provision and manage the cloud infrastructure.

Amazon CloudWatch provides visibility into Lambda execution logs and operational metrics. A CloudWatch metric alarm monitors Lambda errors and helps identify potential application issues.

The project demonstrates how multiple AWS services can work together to deliver, deploy, test, and monitor a practical serverless application.

## Architecture

### Cloud Invoice Manager Architecture

![Cloud Invoice Manager Architecture](architecture/cloud-invoice-architecture.png)

The architecture includes the application services and the monitoring components used to observe Lambda execution.

### How It Works

1. A user interacts with the web application hosted in an Amazon S3 static website bucket.
2. The frontend sends HTTP requests to Amazon API Gateway.
3. API Gateway invokes the AWS Lambda function.
4. Lambda processes requests and interacts with DynamoDB to manage invoice metadata.
5. For document uploads, Lambda generates a pre-signed S3 URL and returns it to the frontend.
6. The frontend uses the pre-signed URL to upload the document directly to the separate private S3 bucket.
7. The frontend submits the invoice details and document information to the backend, where Lambda stores the invoice metadata in DynamoDB.
8. For document downloads, Lambda generates temporary pre-signed URLs that allow the frontend to retrieve documents from S3.
9. Amazon CloudWatch Logs collects Lambda execution logs for monitoring and troubleshooting.
10. Amazon CloudWatch Metrics tracks Lambda invocations, errors, execution duration, throttles, and concurrent executions.
11. A CloudWatch metric alarm monitors the Lambda Errors metric and changes state when the configured error threshold is reached.
12. Terraform is used to provision and manage the AWS infrastructure, including the CloudWatch monitoring alarm.

## AWS Services Used

| Service | Purpose |
|---|---|
| Amazon S3 | Hosts the frontend website and stores invoice documents in a separate private bucket |
| AWS Lambda | Runs the Python serverless backend |
| Amazon API Gateway | Exposes HTTP endpoints for frontend-to-backend communication |
| Amazon DynamoDB | Stores invoice metadata |
| AWS IAM | Controls permissions for Lambda access to AWS resources |
| Amazon CloudWatch Logs | Collects Lambda execution logs |
| Amazon CloudWatch Metrics | Tracks Lambda operational metrics |
| Amazon CloudWatch Alarms | Monitors Lambda errors and evaluates configured thresholds |
| Terraform | Provisions and manages AWS infrastructure |

## Application Features

- **Dashboard:** Displays invoice information and summary metrics.
- **Create invoices:** Adds invoice details and supporting documents.
- **View invoices:** Retrieves and displays saved invoice records.
- **Search and filter:** Helps users find invoices using available fields and status filters.
- **Edit invoices:** Updates existing invoice information.
- **Delete invoices:** Removes invoice metadata and its associated document from S3.
- **Document upload:** Uses pre-signed URLs to upload invoice documents to S3.
- **Document download:** Generates pre-signed URLs to retrieve stored invoice documents.

## Technology Stack

### Frontend

- HTML
- CSS
- JavaScript

### Backend

- Python 3.12
- AWS Lambda
- Boto3

### Cloud Infrastructure

- Amazon API Gateway HTTP API
- Amazon DynamoDB
- Amazon S3
- AWS IAM
- Amazon CloudWatch Logs
- Amazon CloudWatch Metrics
- Amazon CloudWatch Alarms

### Infrastructure as Code

- Terraform

### Testing and Development

- Python unittest
- Node.js syntax checking
- AWS CLI
- Visual Studio Code
- Git and GitHub

## Project Structure

```text
cloud-invoice-manager/
├── .vscode/
│   └── settings.json
├── architecture/
│   └── cloud-invoice-architecture.png
├── backend/
│   └── lambda/
│       └── handler.py
├── demo/
├── docs/
│   ├── screenshots/
│   ├── architecture-decisions.md
│   ├── implementation-guide.md
│   ├── security-and-iam.md
│   └── testing-and-troubleshooting.md
├── frontend/
│   ├── index.html
│   ├── styles.css
│   └── app.js
├── infrastructure/
│   ├── .terraform.lock.hcl
│   ├── api_gateway.tf
│   ├── dynamodb.tf
│   ├── frontend.tf
│   ├── iam.tf
│   ├── lambda.tf
│   ├── monitoring.tf
│   ├── outputs.tf
│   ├── providers.tf
│   ├── s3.tf
│   └── variables.tf
├── tests/
│   └── test_handler.py
├── .gitignore
└── README.md
```

The tree shows the main project files. The `demo/` directory is reserved for the project demonstration video.

## API Endpoints

The backend exposes the following HTTP routes:

| Method | Endpoint | Description |
|---|---|---|
| GET | `/invoices` | Retrieve invoices |
| GET | `/invoices/{id}` | Retrieve a specific invoice |
| POST | `/invoices/upload-url` | Generate a pre-signed upload URL |
| POST | `/invoices` | Create an invoice |
| PUT | `/invoices/{id}` | Update an invoice |
| GET | `/invoices/{id}/download-url` | Generate a document download URL |
| DELETE | `/invoices/{id}` | Delete an invoice and its associated document |

## Infrastructure Deployment

The AWS infrastructure is managed using Terraform.

### Prerequisites

Install and configure:

- AWS CLI
- Terraform
- Python 3.12
- Git

You also need an AWS account and an IAM identity with permissions to create and manage the resources defined in the Terraform configuration.

### 1. Clone the Repository

```bash
git clone https://github.com/aj-sys/cloud-invoice-manager.git
cd cloud-invoice-manager
```

### 2. Configure AWS Credentials

Configure the AWS CLI using your own IAM identity:

```bash
aws configure
```

Never commit AWS access keys, secret keys, session tokens, or other credentials to GitHub.

### 3. Initialise Terraform

```bash
cd infrastructure
terraform init
```

### 4. Validate the Configuration

```bash
terraform validate
```

### 5. Review the Deployment Plan

```bash
terraform plan
```

Review the proposed infrastructure changes carefully before deployment.

### 6. Deploy the Infrastructure

```bash
terraform apply
```

Confirm deployment only after reviewing the plan and understanding the resources and potential AWS charges.

### 7. View Deployment Outputs

```bash
terraform output
```

The outputs include the API endpoint, website endpoint, Lambda function name, DynamoDB table name, and S3 bucket names.

**Important:** AWS services may incur charges. Review current AWS pricing and monitor your account usage. When the demonstration is complete, review the Terraform destroy plan and remove resources you no longer need.

## Testing and Validation

The application was tested locally and against the deployed AWS environment.

### Automated Tests

The backend test suite contains 21 automated unit tests, covering invoice operations, input validation, error handling, and application logic.

The tests include:

- Invoice creation and retrieval.
- Prevention of accidental invoice overwrites using DynamoDB conditional writes.
- Invoice updates, including handling invoices that no longer exist.
- Invoice deletion.
- Document upload validation and pre-signed URL generation.
- Invalid input and error handling.
- JSON serialization and API response handling.

Run the tests from the project root:

```bash
python -m unittest discover -s tests -v
```

### Syntax Validation

Python backend syntax:

```bash
python -m py_compile backend/lambda/handler.py
```

JavaScript frontend syntax:

```bash
node --check frontend/app.js
```

### Live AWS Testing

The deployed application was tested for:

- Website availability.
- API communication.
- Invoice creation and retrieval.
- Invoice editing.
- Invoice deletion.
- PDF document upload and download.
- DynamoDB metadata storage.
- S3 document storage.
- Removal of associated S3 documents after invoice deletion.
- Lambda execution and CloudWatch logging.

The application successfully completed the tested invoice-management workflows.

## Monitoring and Observability

Amazon CloudWatch was configured to provide operational visibility into the deployed Lambda function.

### CloudWatch Logs

The Lambda function sends execution logs to:

```text
/aws/lambda/cloud-invoice-manager-dev-api
```

The log group is configured with a 14-day retention period.

The logs were inspected to review Lambda execution activity, including:

- Invocation start and completion records.
- Execution duration.
- Billed duration.
- Configured memory allocation.
- Maximum memory used.

No errors or Python tracebacks were visible in the inspected log entries.

### CloudWatch Metrics

The following Lambda metrics were reviewed:

| Metric | Statistic | Purpose |
|---|---|---|
| Invocations | Sum | Measures the total number of function invocations |
| Errors | Sum | Measures the number of failed invocations |
| Throttles | Sum | Tracks requests rejected because of concurrency limits |
| Duration | Average and Maximum | Measures Lambda execution time |
| ConcurrentExecutions | Maximum | Shows the highest number of simultaneous executions |

### Observed Monitoring Results

During the December 3, 2026 test activity, the following results were observed:

| Metric | Observed result |
|---|---|
| Invocations | 17 across two five-minute periods |
| Errors | 0 across the two reported periods |
| Throttles | 0 across the three reported periods |
| Average duration | Approximately 46.99–53.19 milliseconds |
| Maximum duration | Approximately 137.3–301.38 milliseconds |
| Maximum memory used | 96 MB out of 256 MB allocated |

These results reflect the test workload and the specific metric periods inspected. They should not be interpreted as performance benchmarks under production traffic.

### CloudWatch Error Alarm

A CloudWatch metric alarm was implemented using Terraform in:

```text
infrastructure/monitoring.tf
```

Alarm configuration:

| Setting | Value |
|---|---|
| Alarm name | `cloud-invoice-manager-dev-api-errors` |
| Monitored function | `cloud-invoice-manager-dev-api` |
| Namespace | `AWS/Lambda` |
| Metric | `Errors` |
| Statistic | `Sum` |
| Threshold | 1 |
| Evaluation period | 300 seconds |
| Evaluation periods | 1 |
| Missing data treatment | `notBreaching` |

The alarm is configured to enter the `ALARM` state when one or more Lambda errors are recorded during a five-minute evaluation period.

The alarm was successfully created through Terraform. CloudWatch subsequently transitioned its state from `INSUFFICIENT_DATA` to `OK`.

This verified that the alarm was created and successfully evaluated the monitored metric without detecting a threshold breach during that evaluation.

The alarm currently provides state monitoring in CloudWatch; no email or SNS notification action is configured.

## Security Considerations

Security controls were implemented with the project's demonstration scope in mind.

### IAM Permissions

The Lambda execution role uses resource-scoped permissions for the DynamoDB table, invoice document objects in S3, and the Lambda CloudWatch log group.

The application does not require administrator-level permissions for normal execution.

### Private Invoice Document Storage

Invoice documents are stored in a separate private S3 bucket with:

- S3 Block Public Access enabled.
- Server-side encryption using AES-256.
- A bucket policy requiring secure transport (HTTPS/TLS).

### Pre-signed URLs

Pre-signed URLs provide temporary access to invoice documents without making the document bucket public.

### Known Security Limitations

This is a portfolio demonstration, not a production-ready financial application.

- The API currently has no user authentication or authorisation.
- The API Gateway routes do not currently have an authorizer configured.
- The public website is hosted on an S3 website endpoint using HTTP.
- The application is intended for fictional demonstration data only.

Production deployment would require authentication, appropriate user-level access controls, HTTPS delivery, stronger operational safeguards, and additional security testing.

CORS configuration is not a substitute for API authentication.

## Screenshots and Evidence

The following screenshots document the application's development, AWS deployment, testing, storage configuration, and monitoring.

### 1. Local Application Development

#### Invoice Dashboard

![Invoice Dashboard](docs/screenshots/01-invoice-dashboard-local.png)

#### Invoice Added Locally

![Invoice Added Locally](docs/screenshots/02-invoice-added-locally.png)

#### Invoice Search and Filter

![Invoice Search and Filter](docs/screenshots/03-invoice-search-and-filter.png)

#### Invoice Filter Count

![Invoice Filter Count](docs/screenshots/04-invoice-filter-count.png)

#### Clear Invoice Filters

![Clear Invoice Filters](docs/screenshots/05-clear-invoice-filters.png)

#### Invoice Delete Feature

![Invoice Delete Feature](docs/screenshots/06-invoice-delete-feature.png)

#### Invoice Edit Feature

![Invoice Edit Feature](docs/screenshots/07-invoice-edit-feature.png)

#### Live Server Local Dashboard

![Live Server Local Dashboard](docs/screenshots/08-live-server-local-dashboard.png)

### 2. AWS Infrastructure Deployment

#### Terraform Deployment

![Terraform Deployment](docs/screenshots/09-terraform-deployment.png)

#### Terraform Validation and Resources

![Terraform Validation and Resources](docs/screenshots/10-terraform-validation-and-resources.png)

#### Lambda Function

![Lambda Function](docs/screenshots/11-lambda-function.png)

#### API Gateway Routes

![API Gateway Routes](docs/screenshots/12-api-gateway-routes.png)

#### DynamoDB Table

![DynamoDB Table](docs/screenshots/13-dynamodb-table.png)

#### API Invoice List

![API Invoice List](docs/screenshots/14-api-invoice-list.png)

#### Lambda IAM Permissions

![Lambda IAM Permissions](docs/screenshots/15-lambda-iam-permissions.png)

#### CloudWatch Lambda Logs

![CloudWatch Lambda Logs](docs/screenshots/16-cloudwatch-lambda-logs.png)

### 3. Hosted Application Testing

#### Live AWS Website

![Live AWS Website](docs/screenshots/17-live-aws-website.png)

#### Hosted Invoice Created

![Hosted Invoice Created](docs/screenshots/18-hosted-invoice-created.png)

#### Hosted Invoice Download

![Hosted Invoice Download](docs/screenshots/19-hosted-invoice-download.png)

### 4. Amazon S3 Storage

#### S3 Frontend Website Bucket

![S3 Frontend Website Bucket](docs/screenshots/20-s3-frontend-website-bucket.png)

#### S3 Private Invoice Documents Bucket

![S3 Private Invoice Documents Bucket](docs/screenshots/21-s3-private-invoices-bucket.png)

#### S3 Bucket Security Settings – Screenshot 1

![S3 Bucket Security Settings 1](docs/screenshots/22-s3-bucket-security-settings1.png)

#### S3 Bucket Security Settings – Screenshot 2

![S3 Bucket Security Settings 2](docs/screenshots/22-s3-bucket-security-settings2.png)

### 5. CloudWatch Monitoring

#### Lambda Metrics Dashboard – Screenshot 1

![CloudWatch Lambda Metrics 1](docs/screenshots/23-cloudwatch-lambda-metrics1.png)

#### Lambda Metrics Dashboard – Screenshot 2

![CloudWatch Lambda Metrics 2](docs/screenshots/23-cloudwatch-lambda-metrics2.png)

#### Lambda Metrics Dashboard – Screenshot 3

![CloudWatch Lambda Metrics 3](docs/screenshots/23-cloudwatch-lambda-metrics3.png)

#### Lambda Error Alarm Details – Screenshot 1

![CloudWatch Error Alarm Details 1](docs/screenshots/24-cloudwatch-error-alarm-details1.png)

#### Lambda Error Alarm Details – Screenshot 2

![CloudWatch Error Alarm Details 2](docs/screenshots/24-cloudwatch-error-alarm-details2.png)

#### Lambda Alarm History

![CloudWatch Alarm History](docs/screenshots/25-cloudwatch-alarm-history.png)

#### Lambda Execution Logs

![CloudWatch Lambda Logs](docs/screenshots/26-cloudwatch-lambda-logs.png)

## Additional Documentation

Additional project documentation is available in the `docs/` directory:

- **Architecture Decisions** – Design and implementation decisions.
- **Implementation Guide** – Project implementation details.
- **Security and IAM** – IAM permissions and security configuration.
- **Testing and Troubleshooting** – Test procedures and troubleshooting notes.

## Key Learning Outcomes

This project provided practical experience with:

- Designing and deploying a serverless AWS application.
- Connecting a frontend to an API Gateway HTTP API.
- Building Python-based AWS Lambda functions.
- Working with DynamoDB for application data persistence.
- Managing private document storage using Amazon S3.
- Using pre-signed URLs for temporary document access.
- Configuring IAM roles and resource-level permissions.
- Provisioning AWS resources using Terraform.
- Reviewing deployment plans and managing infrastructure changes.
- Troubleshooting AWS service integrations.
- Monitoring Lambda execution through CloudWatch Logs and Metrics.
- Creating and managing CloudWatch metric alarms using Terraform.
- Interpreting Lambda execution metrics and alarm state transitions.
- Testing CRUD operations and document lifecycle management.
- Documenting architecture, deployment, security, and monitoring evidence.

## Future Improvements

Potential improvements for a production-oriented version include:

- User authentication and role-based access control.
- HTTPS delivery through Amazon CloudFront.
- Improved input validation and API error handling.
- Pagination and more efficient DynamoDB access patterns.
- Automated deployment through GitHub Actions.
- Infrastructure and application security scanning.
- Enhanced monitoring, alarms, and operational dashboards.
- SNS notifications for CloudWatch alarm state changes.
- Audit logging and backup/recovery procedures.

## Author

**Ajara Amadu**

AWS Certified Solutions Architect – Associate | Cloud Trainer | Building Practical AWS and DevOps Projects

- **GitHub:** [github.com/aj-sys](https://github.com/aj-sys)
- **LinkedIn:** [Ajara Amadu](https://www.linkedin.com/in/ajara-amadu-profile)
- **Medium:** [medium.com/@ajara811](https://medium.com/@ajara811)

## Project Demonstration

Watch the walkthrough of the Cloud Invoice Manager application, including its features, AWS architecture, Terraform infrastructure, and CloudWatch monitoring.

**▶ Watch the Cloud Invoice Manager Demo**

*Built as a practical AWS serverless and Infrastructure-as-Code portfolio project.*