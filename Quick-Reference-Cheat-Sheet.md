# RBAC + JWT Authentication - Quick Reference Cheat Sheet

## 🔑 Permission Token Format

```
category:{categoryId}.module:{moduleId}.feature:{featureId}.permission:{access}
```

**Examples:**

```
category:crm.module:core.feature:contacts.permission:view
category:payments.module:invoice.feature:invoice.permission:create
category:automation.module:workflows.feature:workflows.permission:admin
category:payments.module:payments-core.feature:orders.permission:edit
```

---

## 🎯 Common Actions

| Action   | Description                 |
| -------- | --------------------------- |
| `view`   | Read access to resources    |
| `create` | Create new resources        |
| `edit`   | Modify existing resources   |
| `delete` | Remove resources            |
| `manage` | Combined create/edit/delete |
| `admin`  | Full administrative access  |

---

## 📍 Scope Types (Hierarchy)

```
global → organization → company → location
(widest)                          (most specific)
```

**Scope Chain Example:**

```json
[
  { "scopeType": "location", "scopeId": "loc_123" },
  { "scopeType": "company", "scopeId": "comp_456" },
  { "scopeType": "organization", "scopeId": "org_789" },
  { "scopeType": "global" }
]
```

---

## 🚀 Quick Commands

### 1. Generate JWT Token

```bash
curl -X POST https://dev.leadconnectorhq.com/rbac/auth/token \
  -H "Content-Type: application/json" \
  -d '{
    "principalType": "user",
    "principalId": "usr_123",
    "scopeChain": [
      {"scopeType": "location", "scopeId": "loc_456"},
      {"scopeType": "global"}
    ]
  }'
```

### 2. Verify Token

```bash
curl -X POST https://dev.leadconnectorhq.com/rbac/auth/verify \
  -H "Content-Type: application/json" \
  -d '{"token": "YOUR_TOKEN"}'
```

### 3. Refresh Token

```bash
curl -X POST https://dev.leadconnectorhq.com/rbac/auth/refresh \
  -H "Content-Type: application/json" \
  -d '{"refreshToken": "YOUR_REFRESH_TOKEN"}'
```

### 4. Create Role

```bash
curl -X POST https://dev.leadconnectorhq.com/rbac/roles \
  -H "Content-Type: application/json" \
  -d '{
    "roleId": "role-name",
    "name": "Role Display Name",
    "bindings": ["category:cat.module:mod.feature:feat.permission:view"]
  }'
```

### 5. Grant Role

```bash
curl -X POST https://dev.leadconnectorhq.com/rbac/roles/grant \
  -H "Content-Type: application/json" \
  -d '{
    "principalType": "user",
    "principalId": "usr_123",
    "scopeType": "location",
    "scopeId": "loc_456",
    "roleId": "role-name"
  }'
```

### 6. Check Permission

```bash
curl -X POST https://dev.leadconnectorhq.com/rbac/check-access \
  -H "Content-Type: application/json" \
  -d '{
    "principalType": "user",
    "principalId": "usr_123",
    "scopeChain": [{"scopeType": "location", "scopeId": "loc_456"}],
    "resource": "category:payments.module:invoice.feature:invoice.permission:create"
  }'
```

### 7. Register Component

```bash
curl -X POST https://dev.leadconnectorhq.com/components/register \
  -H "Content-Type: application/json" \
  -d '{
    "componentId": "btn.payments.invoices.create",
    "componentType": "button",
    "moduleId": "payments",
    "permissions": {
      "any": ["category:payments.module:invoice.feature:invoice.permission:create"]
    }
  }'
```

### 8. List Features

```bash
# List all features
curl -X GET https://dev.leadconnectorhq.com/features/list

# Search features by category
curl -X GET "https://dev.leadconnectorhq.com/features/search?categoryId=payments"

# List all categories
curl -X GET https://dev.leadconnectorhq.com/features/categories

# List all modules
curl -X GET https://dev.leadconnectorhq.com/features/modules
```

### 9. Create Feature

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

### 10. List Components

```bash
# List all components
curl -X GET https://dev.leadconnectorhq.com/components/list

# List components by module
curl -X GET "https://dev.leadconnectorhq.com/components/list?moduleId=payments"

# List components by feature
curl -X GET "https://dev.leadconnectorhq.com/components/list?featureId=invoices"
```

---

## 🔐 Frontend Usage

### Generate and Store Token

```typescript
const response = await fetch('/rbac/auth/token', {
  method: 'POST',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({
    principalType: 'user',
    principalId: userId,
    scopeChain: [{ scopeType: 'location', scopeId: locationId }],
  }),
})

const { accessToken, refreshToken } = await response.json()
localStorage.setItem('accessToken', accessToken)
localStorage.setItem('refreshToken', refreshToken)
```

### Use Token in API Calls

```typescript
const response = await fetch('/api/invoices', {
  headers: {
    Authorization: `Bearer ${localStorage.getItem('accessToken')}`,
  },
})
```

### Check Permission from Token

```typescript
import jwt_decode from 'jwt-decode'

const token = localStorage.getItem('accessToken')
const { permissions } = jwt_decode(token)

const canCreate = permissions.includes(
  'category:payments.module:invoice.feature:invoice.permission:create',
)
```

### Auto-Refresh Token

```typescript
// Refresh 5 minutes before expiry
const token = localStorage.getItem('accessToken')
const { exp } = jwt_decode(token)
const timeUntilExpiry = exp * 1000 - Date.now()

if (timeUntilExpiry < 5 * 60 * 1000) {
  const refreshToken = localStorage.getItem('refreshToken')
  const response = await fetch('/rbac/auth/refresh', {
    method: 'POST',
    body: JSON.stringify({ refreshToken }),
  })
  const { accessToken } = await response.json()
  localStorage.setItem('accessToken', accessToken)
}
```

---

## 🛡️ Backend Protection

### Protect Controller with Guard

```typescript
import { Controller, Post, UseGuards } from '@nestjs/common'
import { RbacGuard } from './rbac/rbac.guard'
import { RequireRbac } from './rbac/rbac.decorator'

@Controller('invoices')
@UseGuards(RbacGuard)
export class InvoicesController {
  @Post()
  @RequireRbac({ resource: 'module:payments.permission:invoices.create' })
  async create(@Body() data: CreateInvoiceDto) {
    return this.invoicesService.create(data)
  }
}
```

### Manual Permission Check

```typescript
const result = await this.rbacService.checkAccess({
  principalType: 'user',
  principalId: userId,
  scopeChain: [...],
  resource: 'module:payments.permission:invoices.create'
})

if (!result.allow) {
  throw new ForbiddenException('Insufficient permissions')
}
```

---

## 📊 Common Queries

### List User's Roles

```bash
curl "https://dev.leadconnectorhq.com/rbac/assignments?principalType=user&principalId=usr_123"
```

### Get All User Permissions

```bash
curl "https://dev.leadconnectorhq.com/rbac/principals/user/usr_123/permissions?scopeType=location&scopeId=loc_456"
```

### List All Roles

```bash
curl https://dev.leadconnectorhq.com/rbac/roles
```

### List Components by Module

```bash
curl "https://dev.leadconnectorhq.com/components/list?moduleId=payments"
```

### List Features by Category

```bash
curl "https://dev.leadconnectorhq.com/features/search?categoryId=payments"
```

### Get Feature by ID

```bash
curl "https://dev.leadconnectorhq.com/features/invoice"
```

### Health Check

```bash
curl https://dev.leadconnectorhq.com/rbac/health
```

---

## 🐛 Troubleshooting

### Permission Denied

```bash
# 1. Check user's assignments
curl "https://dev.leadconnectorhq.com/rbac/assignments?principalId=usr_123"

# 2. Verify role bindings
curl https://dev.leadconnectorhq.com/rbac/roles/ROLE_ID

# 3. Check all user permissions
curl "https://dev.leadconnectorhq.com/rbac/principals/user/usr_123/permissions"
```

### Token Issues

```bash
# Verify token
curl -X POST https://dev.leadconnectorhq.com/rbac/auth/verify \
  -d '{"token": "YOUR_TOKEN"}'

# Refresh expired token
curl -X POST https://dev.leadconnectorhq.com/rbac/auth/refresh \
  -d '{"refreshToken": "YOUR_REFRESH_TOKEN"}'

# Revoke token
curl -X DELETE https://dev.leadconnectorhq.com/rbac/auth/revoke \
  -d '{"refreshToken": "YOUR_REFRESH_TOKEN"}'
```

---

## ⚙️ Environment Variables

```bash
# Required
JWT_SECRET=your-256-bit-secret-key
JWT_REFRESH_SECRET=your-256-bit-refresh-secret-key

# Generate secure secret
node -e "console.log(require('crypto').randomBytes(64).toString('hex'))"
```

---

## 📦 Component Types

| Type       | ID Format                          | Example                        |
| ---------- | ---------------------------------- | ------------------------------ |
| Navigation | `nav.{module}.{feature}`           | `nav.payments.invoices`        |
| Page       | `page.{module}.{feature}`          | `page.payments.invoices.list`  |
| Tab        | `tab.{module}.{feature}.{tab}`     | `tab.crm.contacts.general`     |
| Button     | `btn.{module}.{feature}.{action}`  | `btn.payments.invoices.create` |
| Form       | `form.{module}.{feature}.{name}`   | `form.payments.invoices.edit`  |
| Field      | `field.{module}.{feature}.{field}` | `field.crm.contacts.email`     |

---

## 🔄 Token Expiry

| Token Type    | Default Expiry | Purpose            |
| ------------- | -------------- | ------------------ |
| Access Token  | 30 minutes     | API authentication |
| Refresh Token | 30 days        | Renew access token |

---

## 📝 Permission Expression

Components can have `all` (AND) and `any` (OR) requirements:

```json
{
  "permissions": {
    "all": ["module:payments.permission:core.read"],
    "any": [
      "module:payments.permission:invoices.create",
      "module:payments.permission:invoices.manage"
    ]
  }
}
```

**Logic:** User must have ALL tokens in `all` array AND at least ONE token in `any` array.

---

## 🎯 Principal Types

| Type       | Description      | Example ID            |
| ---------- | ---------------- | --------------------- |
| `user`     | Individual users | `usr_123`             |
| `service`  | Service accounts | `svc_api_integration` |
| `location` | Location-level   | `loc_dallas`          |
| `company`  | Company-level    | `comp_acme`           |

---

## 📚 Quick Links

- **Quick Start:** `QUICK_START_GUIDE.md`
- **Full Guide:** `IMPLEMENTATION_GUIDE.md`
- **Features API:** `FEATURES_API_REFERENCE.md` 🆕
- **Components API:** `COMPONENTS_API_REFERENCE.md` 🆕
- **JWT Docs:** `JWT_AUTHENTICATION.md`
- **Main Hub:** `README.md`
- **Postman:** `examples/postman-collection.json`

---

**Keep this handy while developing!** 📌
