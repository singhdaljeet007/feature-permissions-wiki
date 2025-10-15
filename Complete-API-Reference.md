# 📚 Complete API Reference

**Comprehensive API documentation for Features, RBAC, and Components**

**Last Updated:** October 15, 2025  
**Status:** 🟢 Complete

---

## 🔗 Interactive Documentation

**[Try our Interactive Swagger UI →](https://hl-revex.stoplight.io/docs/hl-revex/branches/main/w4i84ocs7hob0-feature-permissions-ap-is)**

Explore and test all API endpoints with the interactive Swagger documentation:
- Try API calls directly from your browser
- See real-time request/response examples
- Download OpenAPI specification
- Auto-generated code samples

---

## Table of Contents

1. [Overview](#overview)
2. [Features API](#features-api) - Manage application features, modules, and categories
3. [RBAC API](#rbac-api) - Roles, permissions, and authentication
   - [Role Management](#role-management-endpoints) - Create and manage roles
   - [Permission Checks](#permission-check-endpoints) - Check access rights
   - [Authentication](#authentication-endpoints) - Token generation and verification
   - [UI Components](#ui-component-endpoints) - Navigation and component endpoints
4. [Components API](#components-api) - Register and manage UI components
5. [Error Codes](#error-codes)
6. [Best Practices](#best-practices)

---

## Overview

This document consolidates all API endpoints for the Feature Permissions Framework. The system is organized into three main APIs:

- **Features API** (`/features`) - Manage the feature hierarchy (Category → Module → Feature)
- **RBAC API** (`/rbac`) - Handle roles, permission checks, authentication, and authorization
- **Components API** (`/components`) - Register UI components with permission controls

> **💡 Tip:** For an interactive experience, use our [Swagger UI](https://hl-revex.stoplight.io/docs/hl-revex/branches/main/w4i84ocs7hob0-feature-permissions-ap-is) to explore and test APIs directly.

### Base URLs

```
Features API:    https://dev.leadconnectorhq.com/features
Components API:  https://dev.leadconnectorhq.com/components
RBAC API:        https://dev.leadconnectorhq.com/rbac
```

### Authentication

All endpoints require Bearer token authentication (except token generation):

```
Authorization: Bearer <access_token>
```

---

# Features API

**Manage application features through a hierarchical structure**

## Feature Hierarchy

```
Category (e.g., Payments, CRM)
  └── Module (e.g., Invoice, Contacts)
      └── Feature (e.g., Create Invoice, View Contacts)
          ├── Legacy Permissions (array)
          └── Permission Tokens (array)
```

---

## List All Features

**GET /features/list**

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

## Search Features

**GET /features/search**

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

---

## Get Feature by ID

**GET /features/:featureId**

Retrieve a specific feature by its featureId.

**Example:**

```bash
curl -X GET https://dev.leadconnectorhq.com/features/invoice
```

---

## List Categories

**GET /features/categories**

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

## List Modules

**GET /features/modules**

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

---

## Create Feature

**POST /features**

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
    "permissions": ["workflows_enabled"],
    "permissionTokens": [
      "category:automation.module:workflows.feature:workflow.permission:admin"
    ],
    "isActive": true
  }'
```

---

## Update Feature

**PUT /features/:id**

Update an existing feature.

**Example:**

```bash
curl -X PUT https://dev.leadconnectorhq.com/features/doc_123 \
  -H "Content-Type: application/json" \
  -d '{
    "featureName": "Advanced Invoices",
    "description": "Create and manage advanced invoices"
  }'
```

---

## Delete Feature

**DELETE /features/:id**

Soft delete a feature (marks as deleted).

**Example:**

```bash
curl -X DELETE https://dev.leadconnectorhq.com/features/doc_123
```

---

## Manage Permission Tokens

### Add Permission Tokens

**POST /features/:featureId/permission-tokens**

```bash
curl -X POST https://dev.leadconnectorhq.com/features/invoice/permission-tokens \
  -H "Content-Type: application/json" \
  -d '{
    "permissionTokens": [
      "category:payments.module:invoice.feature:invoice.permission:edit"
    ]
  }'
```

### Remove Permission Tokens

**DELETE /features/:featureId/permission-tokens**

```bash
curl -X DELETE https://dev.leadconnectorhq.com/features/invoice/permission-tokens \
  -H "Content-Type: application/json" \
  -d '{
    "permissionTokens": [
      "category:payments.module:invoice.feature:invoice.permission:view"
    ]
  }'
```

### Update Permission Tokens

**PUT /features/:featureId/permission-tokens**

Replace all permission tokens for a feature.

```bash
curl -X PUT https://dev.leadconnectorhq.com/features/invoice/permission-tokens \
  -H "Content-Type: application/json" \
  -d '{
    "permissionTokens": [
      "category:payments.module:invoice.feature:invoice.permission:admin"
    ]
  }'
```

---

## Features Caching

The Features API uses Redis caching with 1-Day TTL:

| Cache Key Pattern         | Description          |
| ------------------------- | -------------------- |
| `features:all`            | All features         |
| `features:featureId:{id}` | Specific feature     |
| `features:category:{id}`  | Features by category |
| `features:module:{id}`    | Features by module   |
| `features:categories`     | All categories       |
| `features:modules:all`    | All modules          |

---

# RBAC API

**Role management, permission checks, authentication, and UI management**

## Role Management Endpoints

### Create Role

**POST /rbac/roles**

Create a new role.

**Request Body:**

```typescript
{
  roleId: string;
  name: string;
  description?: string;
  bindings: string[];      // Permission tokens
  isSystemRole?: boolean;
  scopeType?: string;
  scopeId?: string;
  metadata?: object;
}
```

**Example:**

```bash
curl -X POST https://dev.leadconnectorhq.com/rbac/roles \
  -H "Content-Type: application/json" \
  -d '{
    "roleId": "invoice-manager",
    "name": "Invoice Manager",
    "description": "Can manage all invoice operations",
    "bindings": [
      "category:payments.module:invoice.feature:invoice.permission:view",
      "category:payments.module:invoice.feature:invoice.permission:create",
      "category:payments.module:invoice.feature:invoice.permission:edit",
      "category:payments.module:invoice.feature:invoice.permission:delete"
    ],
    "isSystemRole": true
  }'
```

---

### List Roles

**GET /rbac/roles**

List all roles.

**Query Parameters:**

- `isSystemRole` - Filter by system/tenant roles (true/false)
- `scopeType` - Filter by scope type
- `scopeId` - Filter by scope ID

**Example:**

```bash
curl "https://dev.leadconnectorhq.com/rbac/roles?isSystemRole=true"
```

---

### Get Role

**GET /rbac/roles/:roleId**

Get a specific role.

**Example:**

```bash
curl "https://dev.leadconnectorhq.com/rbac/roles/invoice-manager"
```

---

### Update Role

**PUT /rbac/roles/:roleId**

Update an existing role.

**Example:**

```bash
curl -X PUT https://dev.leadconnectorhq.com/rbac/roles/invoice-manager \
  -H "Content-Type: application/json" \
  -d '{
    "description": "Updated description",
    "bindings": [
      "category:payments.module:invoice.feature:invoice.permission:view",
      "category:payments.module:invoice.feature:invoice.permission:create"
    ]
  }'
```

---

### Delete Role

**DELETE /rbac/roles/:roleId**

Delete a role.

**Example:**

```bash
curl -X DELETE https://dev.leadconnectorhq.com/rbac/roles/invoice-manager
```

---

### Grant Role

**POST /rbac/roles/grant**

Grant a role to a principal.

**Example:**

```bash
curl -X POST https://dev.leadconnectorhq.com/rbac/roles/grant \
  -H "Content-Type: application/json" \
  -d '{
    "principalType": "user",
    "principalId": "usr_abc123",
    "scopeType": "location",
    "scopeId": "loc_xyz",
    "roleId": "invoice-manager"
  }'
```

---

### Revoke Role

**POST /rbac/roles/revoke**

Revoke a role from a principal.

**Example:**

```bash
curl -X POST https://dev.leadconnectorhq.com/rbac/roles/revoke \
  -H "Content-Type: application/json" \
  -d '{
    "principalType": "user",
    "principalId": "usr_abc123",
    "scopeType": "location",
    "scopeId": "loc_xyz",
    "roleId": "invoice-manager"
  }'
```

---

## Permission Check Endpoints

### Check Access

**POST /rbac/check-access**

Check if a principal has access to a resource.

**Example:**

```bash
curl -X POST https://dev.leadconnectorhq.com/rbac/check-access \
  -H "Content-Type: application/json" \
  -d '{
    "principalType": "user",
    "principalId": "usr_abc123",
    "scopeChain": [{"scopeType": "location", "scopeId": "loc_xyz"}],
    "resource": "category:payments.module:invoice.feature:invoice.permission:view"
  }'
```

**Response:**

```json
{
  "allow": true,
  "matched": [
    "category:payments.module:invoice.feature:invoice.permission:view"
  ],
  "evaluatedAt": "2025-10-10T10:30:00Z"
}
```

---

### Bulk Check Access

**POST /rbac/check-access/bulk**

Check multiple permissions at once (more efficient).

**Example:**

```bash
curl -X POST https://dev.leadconnectorhq.com/rbac/check-access/bulk \
  -H "Content-Type: application/json" \
  -d '{
    "principalType": "user",
    "principalId": "usr_abc123",
    "scopeChain": [{"scopeType": "global"}],
    "resources": [
      "category:payments.module:invoice.feature:invoice.permission:view",
      "category:payments.module:invoice.feature:invoice.permission:create",
      "category:crm.module:core.feature:contacts.permission:view"
    ]
  }'
```

---

### Get Permissions

**GET /rbac/permissions/:principalId**

Get all permissions for a principal.

**Query Parameters:**

- `principalType` - Type of principal (user, apiKey, serviceAccount)
- `scopeType` - Scope type (global, organization, company, location)
- `scopeId` - Scope ID (if not global)

**Example:**

```bash
curl "https://dev.leadconnectorhq.com/rbac/permissions/usr_abc123?principalType=user&scopeType=location&scopeId=loc_xyz"
```

---

## Authentication Endpoints

### Generate Token

**POST /rbac/auth/token**

Generate access and refresh tokens for a principal.

**Request:**

```typescript
{
  principalType: 'user' | 'apiKey' | 'serviceAccount';
  principalId: string;
  scopeChain: Array<{
    scopeType: 'global' | 'organization' | 'company' | 'location';
    scopeId?: string;
  }>;
  metadata?: object;  // Optional custom data
}
```

**Example:**

```bash
curl -X POST https://dev.leadconnectorhq.com/rbac/auth/token \
  -H "Content-Type: application/json" \
  -d '{
    "principalType": "user",
    "principalId": "usr_abc123",
    "scopeChain": [
      {"scopeType": "location", "scopeId": "loc_xyz"}
    ]
  }'
```

**Response:**

```json
{
  "accessToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "refreshToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "expiresIn": 1800,
  "tokenType": "Bearer"
}
```

---

### Verify Token

**POST /rbac/auth/verify**

Verify an access token and decode its payload.

**Example:**

```bash
curl -X POST https://dev.leadconnectorhq.com/rbac/auth/verify \
  -H "Content-Type: application/json" \
  -d '{"token": "eyJhbGci..."}'
```

---

### Refresh Token

**POST /rbac/auth/refresh**

Refresh an expired access token using a refresh token.

**Example:**

```bash
curl -X POST https://dev.leadconnectorhq.com/rbac/auth/refresh \
  -H "Content-Type: application/json" \
  -d '{"refreshToken": "eyJhbGci..."}'
```

---

### Revoke Token

**POST /rbac/auth/revoke**

Revoke a refresh token (logout).

**Example:**

```bash
curl -X POST https://dev.leadconnectorhq.com/rbac/auth/revoke \
  -H "Content-Type: application/json" \
  -d '{"refreshToken": "eyJhbGci..."}'
```

---

## UI Component Endpoints

### Get Navigation

**GET /rbac/ui/navigation**

Get navigation items filtered by user permissions.

**Query Parameters:**

- `principalType` - Type of principal
- `principalId` - Principal ID
- `scopeChain` - JSON encoded scope chain
- `scope` - Navigation scope (location, company, global)

**Example:**

```bash
curl "https://dev.leadconnectorhq.com/rbac/ui/navigation?principalType=user&principalId=usr_abc123&scopeChain=%5B%7B%22scopeType%22%3A%22global%22%7D%5D&scope=location"
```

---

### Get Tabs

**GET /rbac/ui/tabs**

Get tabs for a specific parent navigation item.

**Query Parameters:**

- `parentId` - Parent component ID
- `principalType` - Type of principal
- `principalId` - Principal ID
- `scopeChain` - JSON encoded scope chain

**Example:**

```bash
curl "https://dev.leadconnectorhq.com/rbac/ui/tabs?parentId=nav.payments-core.payments&principalType=user&principalId=usr_abc123&scopeChain=%5B%7B%22scopeType%22%3A%22global%22%7D%5D"
```

---

### Update Component Order

**POST /rbac/ui/bulk-update-order**

Update the order of multiple UI components.

**Example:**

```bash
curl -X POST https://dev.leadconnectorhq.com/rbac/ui/bulk-update-order \
  -H "Content-Type: application/json" \
  -d '{
    "updates": [
      {"componentId": "tab.invoice.invoice", "order": 3},
      {"componentId": "tab.payments-core.orders", "order": 1},
      {"componentId": "tab.payments-core.subscriptions", "order": 2}
    ]
  }'
```

---

### Toggle Visibility

**POST /rbac/ui/toggle-visibility**

Toggle visibility of a UI component.

**Example:**

```bash
curl -X POST https://dev.leadconnectorhq.com/rbac/ui/toggle-visibility \
  -H "Content-Type: application/json" \
  -d '{
    "componentId": "tab.payments-core.products",
    "isVisible": false
  }'
```

---

### Get All Components

**GET /rbac/components**

Get all registered UI components.

**Query Parameters:**

- `type` - Filter by component type (nav, tab, btn, page, form)
- `moduleId` - Filter by module
- `featureId` - Filter by feature
- `scope` - Filter by scope

**Example:**

```bash
curl "https://dev.leadconnectorhq.com/rbac/components?type=tab&moduleId=payments-core"
```

---

# Components API

**Register and manage UI components with permission-based visibility**

## Component Types

| Type         | ID Format                            | Use Case                  |
| ------------ | ------------------------------------ | ------------------------- |
| `navigation` | `nav.{module}.{feature}`             | Menu items, sidebar links |
| `page`       | `page.{module}.{feature}`            | Full pages/routes         |
| `tab`        | `tab.{module}.{feature}.{tabName}`   | Tab sections              |
| `button`     | `btn.{module}.{feature}.{action}`    | Action buttons            |
| `form`       | `form.{module}.{feature}.{formName}` | Forms                     |
| `field`      | `field.{module}.{feature}.{name}`    | Individual fields         |
| `widget`     | `widget.{module}.{feature}`          | Dashboard widgets         |
| `section`    | `section.{module}.{feature}`         | Page sections             |

---

## Register Component

**POST /components/register**

Register or update a UI component with permission mappings.

**Request Body:**

```typescript
{
  componentId: string;              // Unique identifier
  componentType: ComponentType;     // Type (navigation, button, etc.)
  moduleId: string;                 // Parent module
  featureId?: string;               // Optional feature grouping
  permissions: {
    all?: string[];                 // All required (AND logic)
    any?: string[];                 // At least one required (OR logic)
  };
  metadata?: {
    label?: string;                 // Display label
    icon?: string;                  // Icon name/path
    route?: string;                 // Route path (for navigation)
    description?: string;           // Description
    [key: string]: any;             // Additional metadata
  };
}
```

**Example - Navigation Item:**

```bash
curl -X POST https://dev.leadconnectorhq.com/components/register \
  -H "Content-Type: application/json" \
  -d '{
    "componentId": "nav.payments.invoices",
    "componentType": "navigation",
    "moduleId": "payments",
    "featureId": "invoices",
    "permissions": {
      "any": [
        "category:payments.module:invoice.feature:invoice.permission:view",
        "category:payments.module:invoice.feature:invoice.permission:admin"
      ]
    },
    "metadata": {
      "label": "Invoices",
      "icon": "file-invoice",
      "route": "/payments/invoices"
    }
  }'
```

**Example - Action Button:**

```bash
curl -X POST https://dev.leadconnectorhq.com/components/register \
  -H "Content-Type: application/json" \
  -d '{
    "componentId": "btn.payments.invoices.create",
    "componentType": "button",
    "moduleId": "payments",
    "featureId": "invoices",
    "permissions": {
      "all": [
        "category:payments.module:invoice.feature:invoice.permission:view"
      ],
      "any": [
        "category:payments.module:invoice.feature:invoice.permission:create",
        "category:payments.module:invoice.feature:invoice.permission:admin"
      ]
    },
    "metadata": {
      "label": "Create Invoice",
      "icon": "plus-circle",
      "action": "create"
    }
  }'
```

---

## List Components

**GET /components/list**

List all registered components with optional filtering.

**Query Parameters:**

| Parameter   | Type   | Required | Description          |
| ----------- | ------ | -------- | -------------------- |
| `moduleId`  | string | No       | Filter by module ID  |
| `featureId` | string | No       | Filter by feature ID |

**Example:**

```bash
# List all components
curl -X GET https://dev.leadconnectorhq.com/components/list

# List components in a module
curl -X GET "https://dev.leadconnectorhq.com/components/list?moduleId=payments"

# List components in a feature
curl -X GET "https://dev.leadconnectorhq.com/components/list?featureId=invoices"
```

---

## Permission Expression Logic

Components support flexible permission requirements using AND/OR logic.

### AND Logic (all)

User must have **ALL** permissions in the `all` array:

```json
{
  "permissions": {
    "all": [
      "category:payments.module:invoice.feature:invoice.permission:view",
      "category:payments.module:invoice.feature:invoice.permission:create"
    ]
  }
}
```

**Result:** User needs BOTH view AND create.

### OR Logic (any)

User must have **AT LEAST ONE** permission in the `any` array:

```json
{
  "permissions": {
    "any": [
      "category:payments.module:invoice.feature:invoice.permission:create",
      "category:payments.module:invoice.feature:invoice.permission:admin"
    ]
  }
}
```

**Result:** User needs EITHER create OR admin.

### Combined Logic (all + any)

User must satisfy **BOTH** conditions:

```json
{
  "permissions": {
    "all": ["category:payments.module:invoice.feature:invoice.permission:view"],
    "any": [
      "category:payments.module:invoice.feature:invoice.permission:create",
      "category:payments.module:invoice.feature:invoice.permission:edit",
      "category:payments.module:invoice.feature:invoice.permission:admin"
    ]
  }
}
```

**Result:** User needs view AND (create OR edit OR admin).

---

# Error Codes

## Standard Error Format

```json
{
  "error": {
    "code": "ERROR_CODE",
    "message": "Human-readable error message",
    "details": {}
  },
  "statusCode": 400
}
```

## Common Error Codes

| Status | Code                  | Message                   | Solution                   |
| ------ | --------------------- | ------------------------- | -------------------------- |
| 400    | `INVALID_REQUEST`     | Request validation failed | Check request body format  |
| 401    | `TOKEN_EXPIRED`       | Access token has expired  | Refresh token              |
| 401    | `INVALID_TOKEN`       | Token signature invalid   | Re-authenticate            |
| 403    | `PERMISSION_DENIED`   | Insufficient permissions  | Grant required permissions |
| 404    | `ROLE_NOT_FOUND`      | Role does not exist       | Check roleId               |
| 404    | `COMPONENT_NOT_FOUND` | UI component not found    | Verify componentId         |
| 404    | `FEATURE_NOT_FOUND`   | Feature not found         | Verify featureId           |
| 409    | `ROLE_ALREADY_EXISTS` | Role ID already in use    | Use different roleId       |
| 429    | `RATE_LIMIT_EXCEEDED` | Too many requests         | Implement backoff          |
| 500    | `INTERNAL_ERROR`      | Server error              | Contact support            |

---

# Best Practices

## Feature Naming Conventions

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

## Permission Token Alignment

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

## Component Naming

```typescript
// ✅ Good
{
  componentId: 'btn.payments.invoices.create',
  componentType: 'button',
  moduleId: 'payments',
  featureId: 'invoices'
}

// ❌ Bad
{
  componentId: 'createInvoiceButton',
  componentType: 'button'
}
```

## Use Bulk Operations

```typescript
// ✅ Efficient - Single request
await fetch('/rbac/check-access/bulk', {
  method: 'POST',
  body: JSON.stringify({
    principalType: 'user',
    principalId: 'usr_123',
    scopeChain: [{ scopeType: 'global' }],
    resources: [
      'category:payments.module:invoice.feature:invoice.permission:view',
      'category:payments.module:invoice.feature:invoice.permission:create',
      'category:crm.module:core.feature:contacts.permission:view',
    ],
  }),
})

// ❌ Inefficient - Multiple requests
for (const permission of permissions) {
  await fetch('/rbac/check-access', {
    method: 'POST',
    body: JSON.stringify({ ...payload, resource: permission }),
  })
}
```

---

## Related Documentation

- [[Quick Reference]] - Command cheat sheet
- [[Implementation Guide]] - Step-by-step integration
- [[Frontend Integration]] - React hooks and examples
- [[Backend Integration]] - NestJS decorators and guards
- [[Troubleshooting]] - Common issues and solutions

---

**Need Help?** Contact the Feature Permissions Team  
**Full Documentation:** `https://github.com/GoHighLevel/ghl-revex-backend/wiki`

---

_Last Updated: October 15, 2025_  
_Maintained by: Daljeet Singh_

