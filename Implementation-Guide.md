# Feature Permissions Framework - Implementation Guide

**Last Updated:** October 10, 2025
**Version:** 1.0.0

## Table of Contents

1. [Quick Start](#quick-start)
2. [Core Concepts Overview](#core-concepts-overview)
3. [Step-by-Step Implementation](#step-by-step-implementation)
4. [API Reference](#api-reference)
5. [Code Examples](#code-examples)
6. [JWT Token System](#jwt-token-system)
7. [Best Practices](#best-practices)
8. [Troubleshooting](#troubleshooting)

---

## Quick Start

### Prerequisites

- Access to the GHL backend codebase
- Firestore database access
- Redis instance for caching
- Understanding of RBAC/ABAC concepts

### Installation

The feature-permissions service is already part of the monorepo. To start using it:

```bash
# Start the feature-permissions service
npm run start:dev feature-permissions

# Or in debug mode
npm run start:debug feature-permissions
```

**Base URL:** `https://dev.leadconnectorhq.com/rbac` (or your configured port)

---

## Core Concepts Overview

### 1. Permission Token

The fundamental unit of permission in the system.

**Format:** `module:{moduleId}.permission:{resource}.{action}`

**Examples:**

```
module:crm.permission:contacts.view
module:payments.permission:invoices.create
module:workflows.permission:flows.admin
```

### 2. Roles

Named collections of permission tokens that can be assigned to principals.

**Types:**

- **Global Roles:** System-defined roles (e.g., `location-admin`, `payments-manager`)
- **Tenant Roles:** Custom roles for specific organizations/companies

### 3. Principals

Entities that can hold permissions:

- **user:** Individual users
- **service:** Service accounts for API integrations
- **location:** Location-level permissions
- **company:** Company-level permissions

### 4. Scopes

Permission boundaries in a hierarchy:

- **global:** System-wide
- **organization:** Organization-level
- **company:** Company-level
- **location:** Location-specific

### 5. UI Components

Renderable elements with permission requirements:

- Navigation items, pages, tabs, buttons, forms, fields, API endpoints

---

## Step-by-Step Implementation

### Phase 1: Define Your Permission Tokens

First, identify all the operations that need permission control in your module.

**Example: Invoice Management Module**

```typescript
// List all required permission tokens
const INVOICE_PERMISSIONS = [
  'module:payments.permission:core.read', // Basic module access
  'module:payments.permission:invoices.view', // View invoices
  'module:payments.permission:invoices.create', // Create invoices
  'module:payments.permission:invoices.edit', // Edit invoices
  'module:payments.permission:invoices.delete', // Delete invoices
  'module:payments.permission:invoices.send', // Send invoices
  'module:payments.permission:invoices.manage', // Full management
  'module:payments.permission:invoices.admin', // Admin access
]
```

### Phase 2: Create Roles

Create roles that bundle related permissions.

**API Request:**

```bash
# Create a global role
curl -X POST https://dev.leadconnectorhq.com/rbac/roles \
  -H "Content-Type: application/json" \
  -d '{
    "roleId": "invoice-manager",
    "name": "Invoice Manager",
    "description": "Full management access to invoices",
    "bindings": [
      "module:payments.permission:core.read",
      "module:payments.permission:invoices.view",
      "module:payments.permission:invoices.create",
      "module:payments.permission:invoices.edit",
      "module:payments.permission:invoices.send"
    ]
  }'
```

**Code Example:**

```typescript
import { RbacService } from './rbac/rbac.service'

@Injectable()
export class SetupService {
  constructor(private rbacService: RbacService) {}

  async setupInvoiceRoles() {
    // Create Invoice Viewer role
    await this.rbacService.createRole({
      roleId: 'invoice-viewer',
      name: 'Invoice Viewer',
      description: 'Read-only access to invoices',
      bindings: [
        'module:payments.permission:core.read',
        'module:payments.permission:invoices.view',
      ],
    })

    // Create Invoice Manager role
    await this.rbacService.createRole({
      roleId: 'invoice-manager',
      name: 'Invoice Manager',
      description: 'Full management access to invoices',
      bindings: [
        'module:payments.permission:core.read',
        'module:payments.permission:invoices.view',
        'module:payments.permission:invoices.create',
        'module:payments.permission:invoices.edit',
        'module:payments.permission:invoices.send',
      ],
    })

    // Create Invoice Admin role
    await this.rbacService.createRole({
      roleId: 'invoice-admin',
      name: 'Invoice Admin',
      description: 'Full administrative access to invoices',
      bindings: [
        'module:payments.permission:core.read',
        'module:payments.permission:invoices.view',
        'module:payments.permission:invoices.create',
        'module:payments.permission:invoices.edit',
        'module:payments.permission:invoices.delete',
        'module:payments.permission:invoices.send',
        'module:payments.permission:invoices.manage',
        'module:payments.permission:invoices.admin',
      ],
    })
  }
}
```

### Phase 3: Create Tenant-Specific Roles (Optional)

For custom roles within an organization or company:

```typescript
await this.rbacService.createTenantRole({
  roleId: 'acme-invoice-custom',
  name: 'ACME Custom Invoice Role',
  description: 'Custom role for ACME Corp',
  ownerType: 'organization',
  ownerId: 'org_acme_123',
  bindings: [
    'module:payments.permission:invoices.view',
    'module:payments.permission:invoices.create',
    // Custom permission set
  ],
})
```

### Phase 4: Register Principals

Register users or services that will receive permissions:

```typescript
// Register a user
await this.rbacService.registerPrincipal({
  principalType: 'user',
  principalId: 'usr_john_doe_123',
  displayName: 'John Doe',
  external: false,
})

// Register a service account
await this.rbacService.registerPrincipal({
  principalType: 'service',
  principalId: 'svc_api_integration_456',
  displayName: 'External API Integration',
  external: true,
})
```

### Phase 5: Grant Roles to Principals

Assign roles to principals at specific scopes:

```typescript
// Grant role at location scope
await this.rbacService.grantRole({
  principalType: 'user',
  principalId: 'usr_john_doe_123',
  scopeType: 'location',
  scopeId: 'loc_dallas_456',
  roleId: 'invoice-manager',
})

// Grant role at company scope (applies to all locations in company)
await this.rbacService.grantRole({
  principalType: 'user',
  principalId: 'usr_jane_smith_789',
  scopeType: 'company',
  scopeId: 'comp_acme_123',
  roleId: 'invoice-viewer',
})

// Grant global role (applies everywhere)
await this.rbacService.grantRole({
  principalType: 'user',
  principalId: 'usr_admin_001',
  scopeType: 'global',
  roleId: 'invoice-admin',
})
```

### Phase 6: Grant Direct Permissions (Without Roles)

For fine-grained control, you can grant permissions directly:

```typescript
await this.rbacService.grantRole({
  principalType: 'user',
  principalId: 'usr_contractor_999',
  scopeType: 'location',
  scopeId: 'loc_dallas_456',
  directPermissions: [
    'module:payments.permission:invoices.view',
    'module:payments.permission:invoices.create',
  ],
})
```

### Phase 7: Register UI Components

Register UI components with their permission requirements:

```typescript
// Register navigation item
await this.rbacService.upsertComponentPermission({
  componentId: 'nav.payments.invoices',
  componentType: 'nav',
  moduleId: 'payments',
  featureId: 'invoice',
  permissions: {
    all: ['module:payments.permission:core.read'],
    any: ['module:payments.permission:invoices.view'],
  },
  meta: {
    label: 'Invoices',
    icon: 'invoice',
    route: '/payments/invoices',
  },
  isActive: true,
})

// Register page
await this.rbacService.upsertComponentPermission({
  componentId: 'page.payments.invoices.list',
  componentType: 'page',
  moduleId: 'payments',
  featureId: 'invoice',
  permissions: {
    all: ['module:payments.permission:invoices.view'],
  },
  meta: {
    title: 'Invoice List',
    route: '/payments/invoices',
  },
  isActive: true,
})

// Register button
await this.rbacService.upsertComponentPermission({
  componentId: 'btn.payments.invoices.create',
  componentType: 'button',
  moduleId: 'payments',
  featureId: 'invoice',
  permissions: {
    all: ['module:payments.permission:core.read'],
    any: [
      'module:payments.permission:invoices.create',
      'module:payments.permission:invoices.manage',
    ],
  },
  meta: {
    label: 'Create Invoice',
    action: 'create',
  },
  isActive: true,
})
```

### Phase 8: Check Permissions

#### Single Permission Check

```typescript
const result = await this.rbacService.checkAccess({
  principalType: 'user',
  principalId: 'usr_john_doe_123',
  scopeChain: [
    { scopeType: 'location', scopeId: 'loc_dallas_456' },
    { scopeType: 'company', scopeId: 'comp_acme_123' },
    { scopeType: 'organization', scopeId: 'org_acme_789' },
    { scopeType: 'global' },
  ],
  resource: 'btn.payments.invoices.create',
})

console.log(result)
// Output: { allow: true, matched: ['module:payments.permission:invoices.create'] }
```

#### Bulk Permission Check (Optimized for UI Hydration)

```typescript
const results = await this.rbacService.checkAccessBulk({
  principalType: 'user',
  principalId: 'usr_john_doe_123',
  scopeChain: [
    { scopeType: 'location', scopeId: 'loc_dallas_456' },
    { scopeType: 'company', scopeId: 'comp_acme_123' },
    { scopeType: 'organization', scopeId: 'org_acme_789' },
    { scopeType: 'global' },
  ],
  resources: [
    'nav.payments.invoices',
    'page.payments.invoices.list',
    'btn.payments.invoices.create',
    'btn.payments.invoices.edit',
    'btn.payments.invoices.delete',
  ],
})

console.log(results)
/* Output:
{
  "nav.payments.invoices": { allow: true, matched: [...] },
  "page.payments.invoices.list": { allow: true, matched: [...] },
  "btn.payments.invoices.create": { allow: true, matched: [...] },
  "btn.payments.invoices.edit": { allow: false, matched: [] },
  "btn.payments.invoices.delete": { allow: false, matched: [] }
}
*/
```

### Phase 9: Get All Permissions for a Principal

Retrieve all permissions for a user at a specific scope:

```typescript
const permissions = await this.rbacService.getAllPermissionsForPrincipal(
  'user',
  'usr_john_doe_123',
  'location',
  'loc_dallas_456',
)

console.log(permissions)
/* Output:
{
  tokens: ['module:payments.permission:invoices.view', ...],
  assignments: [...],
  roles: [...],
  directPermissions: [...],
  breakdown: {
    fromRoles: {
      'invoice-manager': ['module:payments.permission:invoices.view', ...]
    },
    fromDirectAssignments: [...]
  }
}
*/
```

---

## API Reference

### Role Management

#### Create Role

```http
POST /rbac/roles
Content-Type: application/json

{
  "roleId": "custom-role",
  "name": "Custom Role",
  "description": "Optional description",
  "bindings": ["module:crm.permission:contacts.view"]
}
```

#### Update Role

```http
PUT /rbac/roles/{roleId}
Content-Type: application/json

{
  "name": "Updated Role Name",
  "bindings": ["module:crm.permission:contacts.view", "module:crm.permission:contacts.create"]
}
```

#### Get Role

```http
GET /rbac/roles/{roleId}
```

#### List Roles

```http
GET /rbac/roles?ownerType=organization&ownerId=org_123&systemOnly=false
```

#### Delete Role

```http
DELETE /rbac/roles/{roleId}
```

#### Create Tenant Role

```http
POST /rbac/roles/tenant
Content-Type: application/json

{
  "roleId": "org-custom-role",
  "name": "Organization Custom Role",
  "ownerType": "organization",
  "ownerId": "org_123",
  "bindings": ["module:crm.permission:contacts.view"]
}
```

### Role Assignments (Grants)

#### Grant Role

```http
POST /rbac/roles/grant
Content-Type: application/json

{
  "principalType": "user",
  "principalId": "usr_123",
  "scopeType": "location",
  "scopeId": "loc_456",
  "roleId": "invoice-manager"
}
```

#### Grant Direct Permissions

```http
POST /rbac/roles/grant
Content-Type: application/json

{
  "principalType": "user",
  "principalId": "usr_123",
  "scopeType": "location",
  "scopeId": "loc_456",
  "directPermissions": [
    "module:payments.permission:invoices.view",
    "module:payments.permission:invoices.create"
  ]
}
```

#### Revoke Role

```http
POST /rbac/roles/revoke
Content-Type: application/json

{
  "principalType": "user",
  "principalId": "usr_123",
  "scopeType": "location",
  "scopeId": "loc_456",
  "roleId": "invoice-manager"
}
```

#### List Assignments

```http
GET /rbac/assignments?principalType=user&principalId=usr_123&scopeType=location
```

### Principal Management

#### Register Principal

```http
POST /rbac/principals
Content-Type: application/json

{
  "principalType": "user",
  "principalId": "usr_123",
  "displayName": "John Doe",
  "external": false
}
```

#### List Principals

```http
GET /rbac/principals?principalType=user&search=john
```

### Component Management

#### Register Component

```http
POST /rbac/components
Content-Type: application/json

{
  "componentId": "btn.payments.invoices.create",
  "componentType": "button",
  "moduleId": "payments",
  "featureId": "invoice",
  "permissions": {
    "all": ["module:payments.permission:core.read"],
    "any": ["module:payments.permission:invoices.create"]
  },
  "meta": {
    "label": "Create Invoice"
  },
  "isActive": true
}
```

#### List Components

```http
GET /rbac/components?moduleId=payments&featureId=invoice
```

#### Delete Component

```http
DELETE /rbac/components/{componentId}
```

### Access Evaluation

#### Single Access Check

```http
POST /rbac/check-access
Content-Type: application/json

{
  "principalType": "user",
  "principalId": "usr_123",
  "scopeChain": [
    { "scopeType": "location", "scopeId": "loc_456" },
    { "scopeType": "company", "scopeId": "comp_789" },
    { "scopeType": "global" }
  ],
  "resource": "btn.payments.invoices.create"
}
```

#### Bulk Access Check

```http
POST /rbac/check-access/bulk
Content-Type: application/json

{
  "principalType": "user",
  "principalId": "usr_123",
  "scopeChain": [
    { "scopeType": "location", "scopeId": "loc_456" }
  ],
  "resources": [
    "nav.payments.invoices",
    "btn.payments.invoices.create"
  ]
}
```

#### Get All Principal Permissions

```http
GET /rbac/principals/user/usr_123/permissions?scopeType=location&scopeId=loc_456
```

### Utility Endpoints

#### Validate Permission Token

```http
POST /rbac/validate-token
Content-Type: application/json

{
  "token": "module:payments.permission:invoices.view"
}
```

#### Health Check

```http
GET /rbac/health
```

---

## JWT Token System

The framework includes a JWT-based token system for secure permission caching and authentication.

### Token Generation

```http
POST /rbac/auth/token
Content-Type: application/json

{
  "principalType": "user",
  "principalId": "usr_123",
  "scopeChain": [
    { "scopeType": "location", "scopeId": "loc_456" }
  ]
}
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

### Token Verification

```http
POST /rbac/auth/verify
Authorization: Bearer <access_token>
```

**Response:**

```json
{
  "valid": true,
  "principalType": "user",
  "principalId": "usr_123",
  "permissions": ["module:payments.permission:invoices.view", ...],
  "scopeChain": [...]
}
```

### Token Refresh

```http
POST /rbac/auth/refresh
Content-Type: application/json

{
  "refreshToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
}
```

**Response:**

```json
{
  "accessToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "expiresIn": 1800,
  "tokenType": "Bearer"
}
```

### Using JWT in Frontend

```typescript
// Login and get token
const loginResponse = await fetch('/rbac/auth/token', {
  method: 'POST',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({
    principalType: 'user',
    principalId: userId,
    scopeChain: [{ scopeType: 'location', scopeId: locationId }]
  })
})

const { accessToken, refreshToken } = await loginResponse.json()

// Store tokens
localStorage.setItem('accessToken', accessToken)
localStorage.setItem('refreshToken', refreshToken)

// Use token in requests
const response = await fetch('/rbac/check-access', {
  method: 'POST',
  headers: {
    'Authorization': `Bearer ${accessToken}`,
    'Content-Type': 'application/json'
  },
  body: JSON.stringify({...})
})

// Refresh expired token
async function refreshAccessToken() {
  const refreshToken = localStorage.getItem('refreshToken')
  const response = await fetch('/rbac/auth/refresh', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ refreshToken })
  })
  const { accessToken } = await response.json()
  localStorage.setItem('accessToken', accessToken)
  return accessToken
}
```

---

## Code Examples

### Backend: Protect API Endpoints

```typescript
import { Controller, Get, Post, UseGuards } from '@nestjs/common'
import { RbacGuard } from './rbac/rbac.guard'
import { RequireRbac } from './rbac/rbac.decorator'

@Controller('invoices')
@UseGuards(RbacGuard)
export class InvoicesController {
  @Get()
  @RequireRbac({ resource: 'module:payments.permission:invoices.view' })
  async listInvoices() {
    return this.invoicesService.findAll()
  }

  @Post()
  @RequireRbac({ resource: 'module:payments.permission:invoices.create' })
  async createInvoice(@Body() data: CreateInvoiceDto) {
    return this.invoicesService.create(data)
  }
}
```

### Frontend: Conditional Rendering (React)

```typescript
import { useHasPermission, useHasAnyPermission } from './hooks/rbac'

function InvoiceActions() {
  const canCreate = useHasPermission('btn.payments.invoices.create')
  const canEditOrManage = useHasAnyPermission([
    'module:payments.permission:invoices.edit',
    'module:payments.permission:invoices.manage',
  ])

  return (
    <div>
      {canCreate && <Button onClick={handleCreate}>Create Invoice</Button>}
      {canEditOrManage && <Button onClick={handleEdit}>Edit Invoice</Button>}
    </div>
  )
}
```

### Batch Setup Script

```typescript
// scripts/setup-invoice-permissions.ts
import { RbacService } from '../src/rbac/rbac.service'

export async function setupInvoicePermissions(rbacService: RbacService) {
  // 1. Create roles
  await rbacService.createRole({
    roleId: 'invoice-viewer',
    name: 'Invoice Viewer',
    bindings: [
      'module:payments.permission:core.read',
      'module:payments.permission:invoices.view',
    ],
  })

  // 2. Register components
  const components = [
    {
      componentId: 'nav.payments.invoices',
      componentType: 'nav',
      moduleId: 'payments',
      permissions: { all: ['module:payments.permission:invoices.view'] },
    },
    {
      componentId: 'btn.payments.invoices.create',
      componentType: 'button',
      moduleId: 'payments',
      permissions: { any: ['module:payments.permission:invoices.create'] },
    },
  ]

  for (const component of components) {
    await rbacService.upsertComponentPermission(component)
  }

  // 3. Grant roles to users
  await rbacService.grantRole({
    principalType: 'user',
    principalId: 'usr_admin',
    scopeType: 'global',
    roleId: 'invoice-admin',
  })

  console.log('Invoice permissions setup complete!')
}
```

---

## Best Practices

### 1. Permission Token Naming

✅ **Good:**

```
module:payments.permission:invoices.view
module:crm.permission:contacts.create
module:workflows.permission:flows.publish
```

❌ **Bad:**

```
payments_invoice_view (old format)
invoice-view (missing module context)
module:payments:invoice:view (wrong separator)
```

### 2. Role Granularity

Create roles at appropriate levels of granularity:

- **Too Broad:** `super-admin` with all permissions
- **Too Narrow:** `invoice-viewer-dallas-location-only`
- **Just Right:** `invoice-manager`, `invoice-viewer`, `invoice-admin`

### 3. Scope Chain Construction

Always provide a complete scope chain from specific to general:

```typescript
// ✅ Good: Complete hierarchy
const scopeChain = [
  { scopeType: 'location', scopeId: 'loc_123' },
  { scopeType: 'company', scopeId: 'comp_456' },
  { scopeType: 'organization', scopeId: 'org_789' },
  { scopeType: 'global' },
]

// ❌ Bad: Missing intermediate scopes
const scopeChain = [
  { scopeType: 'location', scopeId: 'loc_123' },
  { scopeType: 'global' },
]
```

### 4. Component Registration

Register components during application bootstrap:

```typescript
@Injectable()
export class ComponentRegistrationService implements OnModuleInit {
  constructor(private rbacService: RbacService) {}

  async onModuleInit() {
    await this.registerPaymentsComponents()
  }

  private async registerPaymentsComponents() {
    // Register all payments module components
  }
}
```

### 5. Caching Strategy

The system includes built-in Redis caching. Leverage it:

- Permission checks are cached for 5 minutes
- Bulk checks are cached for 10 minutes
- Role definitions are cached for 30 minutes
- Component registry is cached for 60 minutes

### 6. Error Handling

Always handle permission denials gracefully:

```typescript
try {
  const result = await rbacService.checkAccess({...})
  if (!result.allow) {
    throw new ForbiddenException('Insufficient permissions')
  }
} catch (error) {
  logger.error('Permission check failed', error)
  throw error
}
```

---

## Troubleshooting

### Issue: Permission Denied Despite Correct Role

**Solution:**

1. Verify role is assigned:

```bash
curl https://dev.leadconnectorhq.com/rbac/assignments?principalId=usr_123
```

2. Check role bindings:

```bash
curl https://dev.leadconnectorhq.com/rbac/roles/invoice-manager
```

3. Verify component registration:

```bash
curl https://dev.leadconnectorhq.com/rbac/components?moduleId=payments
```

4. Clear cache:

```typescript
await rbacCacheService.clearAllCaches()
```

### Issue: Slow Performance

**Solutions:**

1. Enable Redis caching (check Redis connection)
2. Use bulk permission checks instead of individual checks
3. Ensure proper Firestore indexes are created
4. Monitor cache hit rates:

```bash
curl https://dev.leadconnectorhq.com/rbac/health
```

### Issue: Token Validation Errors

**Causes:**

- Malformed permission token
- Wrong token format (legacy vs new)

**Solution:**

```bash
curl -X POST https://dev.leadconnectorhq.com/rbac/validate-token \
  -H "Content-Type: application/json" \
  -d '{"token": "module:payments.permission:invoices.view"}'
```

### Issue: JWT Token Expired

**Solution:**

Use the refresh token to get a new access token:

```typescript
const response = await fetch('/rbac/auth/refresh', {
  method: 'POST',
  body: JSON.stringify({ refreshToken }),
})
```

---

## Additional Resources

- **Complete Framework Documentation:** `LOCATION_PERMISSIONS_FRAMEWORK_COMPLETE.md`
- **RBAC Architecture Updates:** `RBAC_ARCHITECTURE_UPDATES.md`
- **Migration Guide:** `RBAC_MIGRATION_EXECUTION_PLAN.md`
- **API Tests:** `apps/feature-permissions/src/rbac/__tests__/`
- **Example Setup:** `apps/feature-permissions/src/rbac/migration/example-location-setup.ts`

---

**Happy Coding! 🚀**
