# 📘 9. Features API Reference

**Last Updated:** October 14, 2025
**Owner:** Daljeet Singh
**Status:** 🟢 Complete

---

## 9.1 Overview

The Features API provides management capabilities for organizing application features through a hierarchical structure: **Category → Module → Feature**. Each feature can have both legacy permissions and modern RBAC permission tokens.

### Base URL

```
https://dev.leadconnectorhq.com/features
```

### Key Concepts

- **Category**: Top-level grouping (e.g., "Payments", "CRM", "Automation")
- **Module**: Mid-level grouping within a category
- **Feature**: Specific functionality or capability
- **Permissions**: Legacy permission IDs (array)
- **Permission Tokens**: RBAC tokens for access control (array)

---

## 9.2 List All Features

### GET /features/list

Get all features in the system.

**Request:** No parameters

**Example:**

```bash
curl -X GET https://dev.leadconnectorhq.com/features/list
```

**Response:**

```json
[
  {
    "id": "doc_123",
    "categoryId": "payments",
    "categoryName": "Payments",
    "moduleId": "invoice",
    "moduleName": "Invoice Management",
    "featureId": "invoice",
    "featureName": "Invoices",
    "featureDescription": "Create and manage invoices",
    "permissions": ["invoices_enabled", "invoices_view"],
    "permissionTokens": [
      "category:payments.module:invoice.feature:invoice.permission:view",
      "category:payments.module:invoice.feature:invoice.permission:create"
    ],
    "isActive": true
  }
]
```

---

## 9.3 Search Features

### GET /features/search

Search features by category, module, or both.

**Query Parameters:**

| Parameter    | Type   | Required | Description           |
| ------------ | ------ | -------- | --------------------- |
| `categoryId` | string | No       | Filter by category ID |
| `moduleId`   | string | No       | Filter by module ID   |

**Examples:**

```bash
# Search by category
curl -X GET "https://dev.leadconnectorhq.com/features/search?categoryId=payments"

# Search by module
curl -X GET "https://dev.leadconnectorhq.com/features/search?moduleId=invoice"

# Search by both
curl -X GET "https://dev.leadconnectorhq.com/features/search?categoryId=payments&moduleId=invoice"
```

**Response:** Array of features matching search criteria (same format as list endpoint).

---

## 9.4 Get Feature by ID

### GET /features/:id

Retrieve a specific feature by its featureId.

**Path Parameters:**

| Parameter   | Type   | Description    |
| ----------- | ------ | -------------- |
| `featureId` | string | The feature ID |

**Example:**

```bash
curl -X GET https://dev.leadconnectorhq.com/features/invoice
```

**Response:**

```json
[
  {
    "id": "doc_123",
    "featureId": "invoice",
    "featureName": "Invoices",
    "categoryId": "payments",
    "moduleId": "invoice",
    "featureType": "saas_product",
    "permissions": ["invoices_enabled"],
    "permissionTokens": [
      "category:payments.module:invoice.feature:invoice.permission:view"
    ],
    "isActive": true
  }
]
```

---

## 9.5 List Categories

### GET /features/categories

Get all feature categories.

**Example:**

```bash
curl -X GET https://dev.leadconnectorhq.com/features/categories
```

**Response:**

```json
[
  {
    "id": "payments",
    "name": "Payments"
  },
  {
    "id": "crm",
    "name": "CRM"
  },
  {
    "id": "automation",
    "name": "Automation"
  }
]
```

---

## 9.6 List Modules

### GET /features/modules

Get all modules or filter by category.

**Query Parameters:**

| Parameter    | Type   | Required | Description           |
| ------------ | ------ | -------- | --------------------- |
| `categoryId` | string | No       | Filter by category ID |

**Example:**

```bash
# Get all modules
curl -X GET https://dev.leadconnectorhq.com/features/modules

# Get modules in a category
curl -X GET "https://dev.leadconnectorhq.com/features/modules?categoryId=payments"
```

**Response:**

```json
[
  {
    "id": "invoice",
    "name": "Invoice Management",
    "categoryId": "payments",
    "categoryName": "Payments",
    "description": "Manage invoices and billing",
    "isActive": true,
    "features": [
      {
        "id": "doc_123",
        "featureId": "invoice",
        "featureName": "Invoices",
        "featureDescription": "Create and manage invoices",
        "isActive": true,
        "permissions": ["invoices_enabled"],
        "permissionTokens": [
          "category:payments.module:invoice.feature:invoice.permission:view"
        ]
      }
    ]
  }
]
```

---

## 9.7 Create Feature

### POST /features

Create a new feature.

**Request Body:**

```typescript
{
  categoryId: string;
  categoryName: string;
  moduleId: string;
  moduleName: string;
  featureId: string;
  featureName: string;
  description?: string;
  permissions: string[];          // Legacy permissions
  permissionTokens: string[];     // RBAC tokens
  isActive?: boolean;             // Default: true
}
```

**Example:**

```bash
curl -X POST https://dev.leadconnectorhq.com/features \
  -H "Content-Type: application/json" \
  -d '{
    "categoryId": "automation",
    "categoryName": "Automation",
    "moduleId": "workflows",
    "moduleName": "Workflow Automation",
    "featureId": "workflow",
    "featureName": "Workflow Builder",
    "description": "Create automated workflows",
    "featureType": "saas_product",
    "permissions": ["workflows_enabled"],
    "permissionTokens": [
      "category:automation.module:workflows.feature:workflow.permission:admin"
    ],
    "isActive": true
  }'
```

**Response:**

```json
{
  "message": "Feature created successfully"
}
```

---

## 9.8 Update Feature

### PUT /features/:id

Update an existing feature.

**Path Parameters:**

| Parameter | Type   | Description           |
| --------- | ------ | --------------------- |
| `id`      | string | Firestore document ID |

**Request Body:** (All fields optional)

```typescript
{
  categoryId?: string;
  categoryName?: string;
  moduleId?: string;
  moduleName?: string;
  featureName?: string;
  description?: string;
  permissions?: string[];
  permissionTokens?: string[];
  isActive?: boolean;
}
```

**Example:**

```bash
curl -X PUT https://dev.leadconnectorhq.com/features/doc_123 \
  -H "Content-Type: application/json" \
  -d '{
    "featureName": "Advanced Invoices",
    "description": "Create and manage advanced invoices"
  }'
```

**Response:**

```json
{
  "message": "Feature updated successfully"
}
```

---

## 9.9 Delete Feature

### DELETE /features/:id

Soft delete a feature (marks as deleted).

**Path Parameters:**

| Parameter | Type   | Description           |
| --------- | ------ | --------------------- |
| `id`      | string | Firestore document ID |

**Example:**

```bash
curl -X DELETE https://dev.leadconnectorhq.com/features/doc_123
```

**Response:**

```json
{
  "message": "Feature deleted successfully"
}
```

---

## 9.10 Manage Legacy Permissions

### POST /features/permissions/:featureId

Add legacy permissions to a feature.

**Request Body:**

```typescript
{
  permissions: string[]
}
```

**Example:**

```bash
curl -X POST https://dev.leadconnectorhq.com/features/invoice/permissions \
  -H "Content-Type: application/json" \
  -d '{"permissions": ["invoices_edit"]}'
```

**Response:**

```json
{
  "message": "Permissions added successfully"
}
```

### DELETE /features/permissions/:featureId

Remove legacy permissions from a feature.

**Request Body:**

```typescript
{
  permissions: string[]
}
```

**Example:**

```bash
curl -X DELETE https://dev.leadconnectorhq.com/features/invoice/permissions \
  -H "Content-Type: application/json" \
  -d '{"permissions": ["invoices_enabled"]}'
```

**Response:**

```json
{
  "message": "Permissions removed successfully"
}
```

---

## 9.11 Manage RBAC Permission Tokens

### POST /features/permission-tokens/:featureId

Add RBAC permission tokens to a feature.

**Request Body:**

```typescript
{
  permissionTokens: string[]
}
```

**Example:**

```bash
curl -X POST https://dev.leadconnectorhq.com/features/invoice/permission-tokens \
  -H "Content-Type: application/json" \
  -d '{
    "permissionTokens": [
      "category:payments.module:invoice.feature:invoice.permission:edit"
    ]
  }'
```

**Response:**

```json
{
  "message": "Permission tokens added successfully"
}
```

### DELETE /features/permission-tokens/:featureId

Remove RBAC permission tokens from a feature.

**Request Body:**

```typescript
{
  permissionTokens: string[]
}
```

**Response:**

```json
{
  "message": "Permission tokens removed successfully"
}
```

### PUT /features/permission-tokens/:featureId

Replace all permission tokens for a feature.

**Request Body:**

```typescript
{
  permissionTokens: string[]
}
```

**Example:**

```bash
curl -X PUT https://dev.leadconnectorhq.com/features/invoice/permission-tokens \
  -H "Content-Type: application/json" \
  -d '{
    "permissionTokens": [
      "category:payments.module:invoice.feature:invoice.permission:admin"
    ]
  }'
```

**Response:**

```json
{
  "message": "Permission tokens updated successfully"
}
```

---

## 9.12 Caching

The Features API uses Redis caching with 5-minute TTL:

| Cache Key Pattern         | Description          |
| ------------------------- | -------------------- |
| `features:all`            | All features         |
| `features:featureId:{id}` | Specific feature     |
| `features:category:{id}`  | Features by category |
| `features:module:{id}`    | Features by module   |
| `features:categories`     | All categories       |
| `features:modules:all`    | All modules          |

Cache is automatically invalidated on create, update, or delete operations.

---

## 9.13 Best Practices

### Feature Naming Conventions

```typescript
// ✅ Good
{
  categoryId: "payments",           // lowercase, kebab-case
  categoryName: "Payments",         // Title Case
  moduleId: "invoice-management",   // lowercase, kebab-case
  moduleName: "Invoice Management", // Title Case
  featureId: "create-invoice",      // lowercase, kebab-case
  featureName: "Create Invoice"     // Title Case
}

// ❌ Bad
{
  categoryId: "PAYMENTS",
  categoryName: "payments",
  moduleId: "Invoice_Management"
}
```

### Permission Token Alignment

Always align permission tokens with feature hierarchy:

```typescript
{
  categoryId: "payments",
  moduleId: "invoice",
  featureId: "invoice",

  // Tokens must match hierarchy
  permissionTokens: [
    "category:payments.module:invoice.feature:invoice.permission:view"
  ]
}
```

---

## 9.14 Frontend Integration Example

```typescript
// Fetch features by category
const features = await fetch('/features/search?categoryId=payments').then((r) =>
  r.json(),
)

// Get all modules
const modules = await fetch('/features/modules').then((r) => r.json())

// Create a feature
await fetch('/features', {
  method: 'POST',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({
    categoryId: 'automation',
    categoryName: 'Automation',
    moduleId: 'workflows',
    moduleName: 'Workflow Automation',
    featureId: 'workflow',
    featureName: 'Workflow Builder',
    permissions: ['workflows_enabled'],
    permissionTokens: [
      'category:automation.module:workflows.feature:workflow.permission:admin',
    ],
    isActive: true,
  }),
})
```

---

## 9.15 Related Documentation

- **Components API** - See Page 10
- **RBAC API** - See Page 8
- **Complete Documentation** - `/apps/feature-permissions/documentation/FEATURES_API_REFERENCE.md`

---

**Need Help?** Contact the Feature Permissions Team
**Full Documentation:** `/apps/feature-permissions/documentation/`
