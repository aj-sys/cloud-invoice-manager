# Security and IAM – Cloud Invoice Manager

## 1. Overview

Security is an important consideration in the design and implementation of Cloud Invoice Manager.

The application uses AWS Identity and Access Management (IAM), Amazon S3 security configurations, pre-signed URLs, and server-side encryption to protect access to AWS resources and stored invoice documents.

This document describes the security controls currently implemented and identifies areas requiring improvement before production use.

## 2. IAM and Least-Privilege Access

### 2.1 Lambda Execution Role

### 2.1 Lambda Execution Role

The backend runs through an AWS Lambda function configured with the Python 3.12 runtime.

The function uses a dedicated IAM execution role to access the AWS resources required by the application.

The execution role provides temporary credentials to the Lambda function, avoiding the need to embed long-term AWS access keys in the application code.

The Lambda function receives the DynamoDB invoice table name and S3 invoice document bucket name through environment variables. This keeps resource identifiers separate from the application logic.

The function is configured with:
- **Runtime:** Python 3.12
- **Memory allocation:** 256 MB
- **Execution timeout:** 30 seconds
- **Handler:** `handler.lambda_handler`

Terraform also manages the deployment package and its source code hash, helping it identify when the Lambda code has changed.
### 2.2 Resource-Scoped Permissions

### 2.2 Resource-Scoped Permissions

The Lambda execution role uses a custom IAM policy that grants permissions for the AWS resources required by the application.

The policy includes:

- **Amazon DynamoDB:** `GetItem`, `PutItem`, `UpdateItem`, `DeleteItem`, and `Scan` permissions scoped to the invoice table.
- **Amazon S3:** `GetObject`, `PutObject`, and `DeleteObject` permissions scoped to objects in the invoice documents bucket.
- **Amazon CloudWatch Logs:** `CreateLogStream` and `PutLogEvents` permissions scoped to the configured Lambda log group.

The S3 permissions cover objects within the designated document bucket rather than individual object prefixes.

The CloudWatch log group is created separately through Terraform, so the Lambda execution role does not need permission to create the log group.

This approach follows the principle of least privilege by limiting access to the resources and operations required by the application.
### 2.3 Why Least Privilege Matters

Least-privilege access reduces the potential impact of compromised credentials or unintended application behaviour.

The Lambda function does not require administrator-level access to perform its normal operations.

## 3. Amazon S3 Security

The application uses separate S3 buckets for frontend hosting and private invoice document storage.

### 3.1 Private Invoice Document Bucket

The invoice document bucket is configured with several security controls through Terraform:

- All four Amazon S3 Block Public Access settings are enabled.
- Server-side encryption using SSE-S3 (AES-256).
- A bucket policy explicitly denying requests that do not use secure transport (HTTPS/TLS).
- S3 Object Ownership configured as `BucketOwnerEnforced`, disabling ACL-based access control.
- `force_destroy = false` to prevent Terraform from automatically deleting a non-empty bucket.

These controls help protect invoice documents from public exposure, support encryption at rest, and enforce secure transport when accessing the document bucket.

### 3.2 Cross-Origin Resource Sharing (CORS)

The invoice document bucket has a CORS configuration that permits browser requests from the specified local development origin and hosted frontend origin.

The configuration allows POST, GET, and HEAD requests and exposes the ETag response header.

CORS controls browser-based cross-origin access. It does not authenticate users or replace IAM permissions and other access controls.

### 3.3 Public Frontend Website Bucket

The frontend is hosted in a separate Amazon S3 bucket configured for static website hosting.

Terraform explicitly permits public read access to website objects through an S3 bucket policy granting `s3:GetObject`.

The frontend bucket configuration:

- Blocks public ACLs.
- Allows the bucket policy to grant public read access.
- Enables static website hosting.
- Uses `index.html` as the index document and error document.
- Does not automatically delete bucket contents when Terraform destroys the infrastructure.

This public access is intentional because visitors need to retrieve the frontend application files.

**Important distinction:** Public access to the frontend website does not mean invoice documents are publicly accessible. Invoice documents remain in a separate private S3 bucket with Block Public Access enabled.

The S3 static website endpoint uses HTTP. HTTPS delivery through Amazon CloudFront remains a potential future improvement.
### 3.2 Separation of Storage Responsibilities

The frontend website and invoice documents are stored separately.

This separation allows the document bucket to remain private while the frontend is served through its own S3 static website endpoint.

The website endpoint uses HTTP and is intended only for demonstration purposes.

## 4. Pre-signed URLs

The application uses Amazon S3 pre-signed URLs to support document uploads and downloads.

### 4.1 Upload Access

The backend generates pre-signed upload requests for invoice documents.

The application performs validation checks, including:

- Supported document file types.
- File size restrictions.
- File extension and content-type consistency.

The frontend uses the generated upload information to send the document to S3.

### 4.2 Download Access

For document downloads, the backend generates temporary pre-signed URLs for stored S3 objects.

This allows access to private documents without making the document bucket publicly accessible.

### 4.3 Security Benefits

Pre-signed URLs:

- Provide temporary access to specific S3 objects.
- Avoid exposing long-term AWS credentials to the frontend.
- Support private document storage.
- Limit access according to the URL's configured expiration and permissions.

Pre-signed URLs should be treated as sensitive bearer links and should not be exposed unnecessarily.

## 5. DynamoDB Data Integrity Controls

The application uses conditional expressions to protect invoice records during write operations.

### 5.1 Preventing Duplicate Invoice Overwrites

Invoice creation uses:

```python
ConditionExpression="attribute_not_exists(id)"
```

This ensures that a new invoice is not written over an existing record with the same primary key.

A duplicate invoice ID results in an HTTP `409 Conflict` response.

### 5.2 Preventing Updates to Missing Records

Invoice updates use:

```python
ConditionExpression="attribute_exists(id)"
```

This ensures that the invoice record exists when the update operation is performed.

If the record no longer exists, the application returns HTTP `404 Not Found`.

These conditional operations improve data integrity and help handle certain concurrent-operation scenarios.

### 5.3 DynamoDB Encryption and Backup Considerations

The invoice table uses Amazon DynamoDB's default encryption at rest, which protects stored data using AWS-owned encryption keys.

The current Terraform configuration does not explicitly configure customer-managed encryption keys or point-in-time recovery.

Automated backup and recovery capabilities should be considered before production use to improve data protection and resilience.

## 6. CloudWatch Logging

AWS Lambda execution logs are sent to Amazon CloudWatch Logs.

CloudWatch supports troubleshooting by providing visibility into function execution and application errors.

The configured log retention period is 14 days.

Care should be taken not to log sensitive invoice information, credentials, or other confidential data.

## 7. Known Security Limitations

The current application is a portfolio demonstration and is not intended for processing real financial or confidential customer information.

The following limitations remain:

### 7.1 No API Authentication or User Authorisation

The API Gateway HTTP API currently has no authorizer configured on its routes.

The application uses the following routes:

- `ANY /{proxy+}`
- `ANY /`

Consequently, the API does not currently authenticate users or enforce user-level access controls.

Anyone who can reach the API endpoints may attempt to invoke the exposed operations.

The API has request throttling configured with a rate limit of 2 requests per second and a burst limit of 5. This provides basic traffic control but does not replace authentication or authorisation.

For production use, an authentication mechanism such as Amazon Cognito should be considered, together with appropriate user-level access controls.

### 7.2 HTTP Static Website Endpoint

The frontend is hosted through an Amazon S3 static website endpoint that uses HTTP.

This is not suitable for production handling of sensitive application traffic.

### 7.3 No User-Level Authorisation

The application does not currently implement role-based access control or ownership checks to restrict invoice records to individual users.

### 7.4 Production Security Requirements

Before production use, the application would require additional controls, including:

- User authentication and authorisation.
- HTTPS delivery, for example through Amazon CloudFront.
- User-level access restrictions.
- Additional API security and validation.
- Security testing and vulnerability assessment.
- Appropriate audit logging and monitoring.
- Backup and recovery procedures.
- Review of data protection and retention requirements.

## 8. Recommended Future Improvements

| Area | Proposed improvement | Purpose |
|---|---|---|
| Authentication | Amazon Cognito | Authenticate application users |
| Authorisation | Role-based access control | Restrict user access to permitted operations |
| HTTPS | Amazon CloudFront | Provide secure frontend delivery |
| API security | Authenticated API requests | Prevent unrestricted API access |
| Monitoring | CloudWatch alarms and dashboards | Improve operational visibility |
| Auditing | Application audit logging | Track important user and data changes |
| Recovery | Backup and recovery procedures | Improve data resilience |
| Security testing | Automated security scanning | Identify configuration and code vulnerabilities |

## 9. Conclusion

Cloud Invoice Manager demonstrates practical application of AWS security principles through IAM execution roles, resource-scoped permissions, private S3 document storage, encryption, pre-signed URLs, and DynamoDB conditional writes.

The project also recognises the distinction between implementing individual security controls and delivering a fully secured production application.

Future development will focus on authentication, authorisation, secure frontend delivery, and stronger operational safeguards.