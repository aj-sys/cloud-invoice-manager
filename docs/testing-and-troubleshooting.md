# Testing and Troubleshooting

## 1. Overview

Cloud Invoice Manager uses automated Python unit tests and syntax validation to verify application logic and identify common development errors.

Testing is performed locally before changes are considered for deployment to AWS.

## 2. Local Testing Environment

The development and testing environment includes:

- Python 3.12
- Python `unittest` framework
- Boto3 and mocked AWS service interactions
- Node.js for JavaScript syntax validation
- Visual Studio Code
- Windows 11 with PowerShell

## 3. Running Automated Tests

From the project root, execute:

```powershell
python -m unittest discover -s tests -v
```

The test suite covers:

- Invoice creation and retrieval.
- Duplicate invoice protection.
- Invoice updates and missing-record handling.
- Invoice deletion.
- Document upload validation.
- Pre-signed URL generation.
- Input validation and error handling.
- JSON serialization and API response handling.

### Latest Local Test Result

- Total tests: 21
- Passed: 21
- Failed: 0

## 4. Syntax Validation

### Python Backend

Check the Lambda handler for Python syntax errors:

```powershell
python -m py_compile backend/lambda/handler.py
```

### JavaScript Frontend

Check the frontend JavaScript for syntax errors:

```powershell
node --check frontend/app.js
```

Both syntax checks completed successfully during the latest local validation.

## 5. Important Application Safeguards

### Duplicate Invoice Protection

Invoice creation uses a DynamoDB conditional write:

```python
ConditionExpression="attribute_not_exists(id)"
```

This prevents an existing invoice record from being overwritten accidentally.

If an invoice with the same ID already exists, the application returns HTTP `409 Conflict`.

### Safe Invoice Updates

Invoice updates use a DynamoDB condition:

```python
ConditionExpression="attribute_exists(id)"
```

This ensures that the invoice still exists when the update is performed.

If the record has been deleted before the update operation completes, the application returns HTTP `404 Not Found`.

These safeguards help maintain data integrity during concurrent operations.

## 6. Troubleshooting

| Issue | Possible cause | Recommended action |
|---|---|---|
| Python syntax error | Incorrect indentation or invalid Python syntax | Review the indicated line in `handler.py` |
| JavaScript syntax error | Invalid JavaScript syntax | Review the indicated line in `app.js` |
| Unit test failure | Incorrect application logic or test expectations | Read the test failure and inspect the relevant handler and test |
| Invoice returns 404 | Invoice record does not exist | Confirm the invoice ID |
| Invoice returns 409 | Duplicate invoice ID | Use a unique invoice ID |
| AWS access denied | IAM permissions are insufficient | Review the Lambda execution role and resource policies |
| S3 upload failure | Invalid file type, size, permissions, or upload URL | Check upload validation and S3 permissions |

## 7. Testing Scope and Limitations

The automated unit tests validate application logic locally. They do not independently prove that every AWS service integration works in the deployed environment.

Live AWS testing is a separate activity involving the deployed application, API Gateway, Lambda, DynamoDB, S3, and CloudWatch.

Changes made locally should undergo appropriate testing before being deployed.

## 8. Future Testing Improvements

Potential improvements include:

- Increasing automated test coverage.
- Adding integration tests for AWS service interactions.
- Introducing automated tests into a GitHub Actions CI/CD pipeline.
- Adding security and dependency scanning.
- Testing failure