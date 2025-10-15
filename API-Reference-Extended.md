# 📘 8. API Reference

**Last Updated:** October 10, 2025
**Owner:** Daljeet Singh
**Status:** 🟢 Complete

---

## 8.1 Authentication Endpoints

### POST /rbac/auth/token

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

### POST /rbac/auth/verify

Verify an access token and decode its payload.

**Request:**

```typescript
{
  token: string
}
```

**Example:**

```bash
curl -X POST https://dev.leadconnectorhq.com/rbac/auth/verify \
  -H "Content-Type: application/json" \
  -d '{"token": "eyJhbGci..."}'
```

**Response:**

```json
{
  "valid": true,
  "payload": {
    "principalType": "user",
    "principalId": "usr_abc123",
    "scopeChain": [...],
    "permissions": ["..."],
    "iat": 1696950000,
    "exp": 1696951800
  }
}
```

### POST /rbac/auth/refresh

Refresh an expired access token using a refresh token.

**Request:**

```typescript
{
  refreshToken: string
}
```

**Example:**

```bash
curl -X POST https://dev.leadconnectorhq.com/rbac/auth/refresh \
  -H "Content-Type: application/json" \
  -d '{"refreshToken": "eyJhbGci..."}'
```

**Response:**

```json
{
  "accessToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "expiresIn": 1800,
  "tokenType": "Bearer"
}
```

### POST /rbac/auth/revoke

Revoke a refresh token (logout).

**Request:**

```typescript
{
  refreshToken: string
}
```

**Example:**

```bash
curl -X POST https://dev.leadconnectorhq.com/rbac/auth/revoke \
  -H "Content-Type: application/json" \
  -d '{"refreshToken": "eyJhbGci..."}'
```

**Response:**

```json
{
  "success": true,
  "message": "Token revoked successfully"
}
```

---

## 8.2 Permission Check Endpoints

### POST /rbac/check-access

Check if a principal has access to a resource.

**Request:**

```typescript
{
  principalType: 'user' | 'apiKey' | 'serviceAccount';
  principalId: string;
  scopeChain: Array<{
    scopeType: string;
    scopeId?: string;
  }>;
  resource: string;  // Permission token
  action?: string;   // Optional specific action
}
```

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

### POST /rbac/check-access/bulk

Check multiple permissions at once (more efficient).

**Request:**

```typescript
{
  principalType: string;
  principalId: string;
  scopeChain: Array<{...}>;
  resources: string[];  // Array of permission tokens
}
```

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

**Response:**

```json
{
  "results": [
    {
      "resource": "category:payments.module:invoice.feature:invoice.permission:view",
      "allow": true
    },
    {
      "resource": "category:payments.module:invoice.feature:invoice.permission:create",
      "allow": true
    },
    {
      "resource": "category:crm.module:core.feature:contacts.permission:view",
      "allow": false
    }
  ]
}
```

### GET /rbac/permissions/:principalId

Get all permissions for a principal.

**Query Parameters:**

- `principalType` - Type of principal (user, apiKey, serviceAccount)
- `scopeType` - Scope type (global, organization, company, location)
- `scopeId` - Scope ID (if not global)

**Example:**

```bash
curl "https://dev.leadconnectorhq.com/rbac/permissions/usr_abc123?principalType=user&scopeType=location&scopeId=loc_xyz"
```

**Response:**

```json
{
  "principalId": "usr_abc123",
  "principalType": "user",
  "permissions": [
    "category:payments.module:invoice.feature:invoice.permission:view",
    "category:payments.module:invoice.feature:invoice.permission:create",
    "category:payments.module:invoice.feature:invoice.permission:edit"
  ],
  "roles": ["invoice-manager"],
  "evaluatedAt": "2025-10-10T10:30:00Z"
}
```

---

## 8.3 Role Management Endpoints

### POST /rbac/roles

Create a new role.

**Request:**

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

**Response:**

```json
{
  "success": true,
  "roleId": "invoice-manager",
  "message": "Role created successfully"
}
```

### GET /rbac/roles

List all roles.

**Query Parameters:**

- `isSystemRole` - Filter by system/tenant roles (true/false)
- `scopeType` - Filter by scope type
- `scopeId` - Filter by scope ID

**Example:**

```bash
curl "https://dev.leadconnectorhq.com/rbac/roles?isSystemRole=true"
```

**Response:**

```json
{
  "roles": [
    {
      "roleId": "invoice-manager",
      "name": "Invoice Manager",
      "description": "Can manage all invoice operations",
      "bindings": ["..."],
      "isSystemRole": true,
      "createdAt": "2025-10-01T00:00:00Z"
    },
    {
      "roleId": "sales-rep",
      "name": "Sales Representative",
      "bindings": ["..."],
      "isSystemRole": true,
      "createdAt": "2025-10-02T00:00:00Z"
    }
  ],
  "total": 2
}
```

### GET /rbac/roles/:roleId

Get a specific role.

**Example:**

```bash
curl "https://dev.leadconnectorhq.com/rbac/roles/invoice-manager"
```

**Response:**

```json
{
  "roleId": "invoice-manager",
  "name": "Invoice Manager",
  "description": "Can manage all invoice operations",
  "bindings": [
    "category:payments.module:invoice.feature:invoice.permission:view",
    "category:payments.module:invoice.feature:invoice.permission:create",
    "category:payments.module:invoice.feature:invoice.permission:edit",
    "category:payments.module:invoice.feature:invoice.permission:delete"
  ],
  "isSystemRole": true,
  "createdAt": "2025-10-01T00:00:00Z",
  "updatedAt": "2025-10-01T00:00:00Z"
}
```

### PUT /rbac/roles/:roleId

Update an existing role.

**Request:** Same as POST /rbac/roles (partial updates allowed)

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

**Response:**

```json
{
  "success": true,
  "message": "Role updated successfully"
}
```

### DELETE /rbac/roles/:roleId

Delete a role.

**Example:**

```bash
curl -X DELETE https://dev.leadconnectorhq.com/rbac/roles/invoice-manager
```

**Response:**

```json
{
  "success": true,
  "message": "Role deleted successfully"
}
```

### POST /rbac/roles/grant

Grant a role to a principal.

**Request:**

```typescript
{
  principalType: string;
  principalId: string;
  scopeType: string;
  scopeId?: string;
  roleId: string;
}
```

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

**Response:**

```json
{
  "success": true,
  "message": "Role granted successfully"
}
```

### POST /rbac/roles/revoke

Revoke a role from a principal.

**Request:** Same as grant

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

**Response:**

```json
{
  "success": true,
  "message": "Role revoked successfully"
}
```

---

## 8.4 UI Component Endpoints

### GET /rbac/ui/navigation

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

**Response:**

```json
[
  {
    "componentId": "nav.payments-core.payments",
    "moduleId": "payments-core",
    "featureId": "payments",
    "permissions": {
      "any": [
        "category:payments.module:payments-core.feature:payments-core.permission:view"
      ]
    },
    "meta": {
      "label": "Payments",
      "icon": "/assets/icons/payments.svg",
      "route": "/location/payments",
      "order": 1,
      "badgeText": "New",
      "badgeColor": "blue",
      "scope": "location",
      "isVisible": true,
      "isActive": true
    }
  }
]
```

### GET /rbac/ui/navigation/:parentId/children

Get child navigation items (tabs) for a parent nav item.

**Example:**

```bash
curl "https://dev.leadconnectorhq.com/rbac/ui/navigation/nav.payments-core.payments/children?principalType=user&principalId=usr_abc123&scopeChain=%5B%7B%22scopeType%22%3A%22global%22%7D%5D"
```

### GET /rbac/ui/tabs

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

**Response:**

```json
[
  {
    "componentId": "tab.invoice.invoice",
    "moduleId": "invoice",
    "featureId": "invoice",
    "permissions": {
      "any": [
        "category:payments.module:invoice.feature:invoice.permission:view"
      ]
    },
    "meta": {
      "label": "Invoices & Estimates",
      "route": "/location/payments/invoices",
      "order": 1,
      "badgeText": "New",
      "badgeColor": "blue"
    }
  },
  {
    "componentId": "tab.payments-core.orders",
    "moduleId": "payments-core",
    "featureId": "orders",
    "permissions": {
      "any": [
        "category:payments.module:payments-core.feature:orders.permission:view"
      ]
    },
    "meta": {
      "label": "Orders",
      "route": "/location/payments/orders",
      "order": 2
    }
  }
]
```

### POST /rbac/ui/bulk-update-order

Update the order of multiple UI components.

**Request:**

```typescript
{
  updates: Array<{
    componentId: string
    order: number
  }>
}
```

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

**Response:**

```json
{
  "success": true,
  "updated": 3
}
```

### POST /rbac/ui/toggle-visibility

Toggle visibility of a UI component.

**Request:**

```typescript
{
  componentId: string;
  isVisible: boolean;
  scopeType?: string;
  scopeId?: string;
}
```

**Example:**

```bash
curl -X POST https://dev.leadconnectorhq.com/rbac/ui/toggle-visibility \
  -H "Content-Type: application/json" \
  -d '{
    "componentId": "tab.payments-core.products",
    "isVisible": false
  }'
```

**Response:**

```json
{
  "success": true,
  "message": "Component visibility updated"
}
```

### GET /rbac/components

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

## 8.6 Error Codes & Responses

### Standard Error Format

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

### Common Error Codes

| Status | Code                  | Message                   | Solution                   |
| ------ | --------------------- | ------------------------- | -------------------------- |
| 400    | `INVALID_REQUEST`     | Request validation failed | Check request body format  |
| 401    | `TOKEN_EXPIRED`       | Access token has expired  | Refresh token              |
| 401    | `INVALID_TOKEN`       | Token signature invalid   | Re-authenticate            |
| 403    | `PERMISSION_DENIED`   | Insufficient permissions  | Grant required permissions |
| 404    | `ROLE_NOT_FOUND`      | Role does not exist       | Check roleId               |
| 404    | `COMPONENT_NOT_FOUND` | UI component not found    | Verify componentId         |
| 409    | `ROLE_ALREADY_EXISTS` | Role ID already in use    | Use different roleId       |
| 429    | `RATE_LIMIT_EXCEEDED` | Too many requests         | Implement backoff          |
| 500    | `INTERNAL_ERROR`      | Server error              | Contact support            |

### Example Error Responses

**Token Expired:**

```json
{
  "error": {
    "code": "TOKEN_EXPIRED",
    "message": "Access token has expired",
    "details": {
      "expiredAt": "2025-10-10T10:00:00Z"
    }
  },
  "statusCode": 401
}
```

**Permission Denied:**

```json
{
  "error": {
    "code": "PERMISSION_DENIED",
    "message": "User does not have required permissions",
    "details": {
      "required": "category:payments.module:invoice.feature:invoice.permission:delete",
      "available": [
        "category:payments.module:invoice.feature:invoice.permission:view",
        "category:payments.module:invoice.feature:invoice.permission:create"
      ]
    }
  },
  "statusCode": 403
}
```

---

## Quick Reference

### Base URL

```
https://dev.leadconnectorhq.com/rbac
```

### Authentication Header

```
Authorization: Bearer <access_token>
```

### Content Type

```
Content-Type: application/json
```

---

## Testing Tools

- **Postman Collection:** Import from `examples/postman-collection.json`
- **cURL Examples:** Available in this documentation
- **Swagger UI:** Available at `https://hl-revex.stoplight.io/docs/hl-revex/branches/main/w4i84ocs7hob0-feature-permissions-ap-is`

---

## Related Pages

- [3. JWT Authentication](#) - Token management details
- [4. RBAC Core System](#) - System architecture
- [9. Features API](#) - Features management 🆕
- [10. Components API](#) - UI components 🆕
- [12. Troubleshooting](#) - Error resolution

---

## 💡 Tips

> **Tip:** Use bulk operations when checking multiple permissions for better performance.

> **Note:** All timestamps are in ISO 8601 format (UTC).

> **Warning:** Never expose JWT secrets in client-side code.
