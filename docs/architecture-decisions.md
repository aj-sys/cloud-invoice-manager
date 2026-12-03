# Architecture Decisions – Cloud Invoice Manager

## 1. Overview

Cloud Invoice Manager is a serverless invoice management application built on Amazon Web Services (AWS).

The architecture was designed to demonstrate how managed AWS services can work together to support invoice record management, document storage, and API-based application operations.

The primary design considerations were simplicity, scalability, cost awareness, security, and maintainability.

## 2. Architecture Decisions

### 2.1 Serverless Architecture

**Decision:** Use AWS Lambda and Amazon API Gateway to implement the backend.

**Reasoning:**

A serverless approach eliminates the need to provision and maintain dedicated application servers.

AWS Lambda executes backend Python code in response to API requests, while API Gateway provides the HTTP interface through which the frontend communicates with the backend.

**Benefits:**
- Reduced server administration.
- Automatic scaling of Lambda executions.
- Pay-per-use execution model.
- Separation of frontend and backend responsibilities.

### 2.2 AWS Lambda for Backend Processing

**Decision:** Use AWS Lambda with Python and Boto3.

**Reasoning:**

Python provides a straightforward way to implement application logic and integrate with AWS services through the Boto3 SDK.

Lambda handles invoice creation, retrieval, updates, deletion, and document-related operations.

**Benefits:**
- Event-driven execution.
- Integration with other AWS services.
- No continuously running application server.
- Centralised backend business logic.

### 2.3 Amazon API Gateway for API Management

**Decision:** Use Amazon API Gateway HTTP API.

**Reasoning:**

The application frontend requires HTTP endpoints to communicate with the Lambda backend.

API Gateway exposes the application operations as REST-style HTTP routes and invokes the Lambda function to process incoming requests.

**Benefits:**
- Centralised API entry point.
- Integration with Lambda.
- Support for standard HTTP methods.
- Separation between frontend and backend implementation.

**Security consideration:** The current API routes use `AuthorizationType NONE`. Authentication and user-level authorisation remain future improvements.

### 2.4 Amazon DynamoDB for Invoice Metadata

**Decision:** Use Amazon DynamoDB as the invoice metadata database.

**Reasoning:**

Invoice records contain structured information such as invoice ID, supplier, amount, date, status, and document references.

DynamoDB provides a managed NoSQL database suitable for storing and retrieving these records without managing database servers.

**Benefits:**
- Managed database infrastructure.
- Flexible item structure.
- Integration with Lambda through Boto3.
- Ability to perform conditional writes.

**Data integrity improvement:**

The application uses DynamoDB conditional expressions to protect invoice records.

For invoice creation:

```python
ConditionExpression="attribute_not_exists(id)"
```

This prevents an existing invoice ID from being overwritten.

For invoice updates:

```python
ConditionExpression="attribute_exists(id)"
```

This ensures that the invoice record still exists when the update is performed.

These safeguards help prevent accidental data replacement and handle certain concurrent-operation scenarios.

### 2.5 Amazon S3 for Document Storage and Frontend Hosting

**Decision:** Use separate S3 buckets for the frontend website and invoice documents.

**Reasoning:**

The frontend consists of static HTML, CSS, and JavaScript files, while invoice documents are stored separately from the metadata database.

This separation allows each storage location to have its own access configuration and purpose.

**Benefits:**
- Durable object storage.
- Separation of application files and uploaded documents.
- Independent storage permissions.
- Integration with Lambda through Boto3.

Invoice documents are stored in a private S3 bucket with Block Public Access enabled, server-side encryption, and a bucket policy requiring secure transport.

The frontend currently uses an S3 static website endpoint, which uses HTTP.

### 2.6 Pre-signed URLs for Document Operations

**Decision:** Use Amazon S3 pre-signed URLs for document uploads and downloads.

**Reasoning:**

The frontend needs to upload and retrieve invoice documents without making the document storage bucket publicly accessible.

Lambda generates temporary pre-signed URLs that allow authorised operations for a limited period.

**Benefits:**
- Temporary access to private S3 objects.
- Reduced need to expose AWS credentials to the frontend.
- Direct document transfer between the browser and S3.
- Better separation of application logic and file transfer.

### 2.7 AWS IAM for Access Control

**Decision:** Use an IAM execution role for the Lambda function.

**Reasoning:**

The backend requires permission to access specific AWS resources, including DynamoDB, S3, and CloudWatch Logs.

An IAM execution role provides temporary credentials to the Lambda function without embedding long-term access keys in the application code.

**Security