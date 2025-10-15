# 📘 RBAC Core System

**Last Updated:** October 13, 2025
**Owner:** Daljeet Singh
**Status:** 🟢 Complete

---

## Overview

The RBAC (Role-Based Access Control) Core is the heart of the Feature Permissions Framework, providing comprehensive role management, permission checks, and policy enforcement.

### Key Capabilities

- ✅ **Role Management** - Create, update, and delete roles with permission bindings
- ✅ **Permission Checks** - Single and bulk access evaluation
- ✅ **Assignment Management** - Grant and revoke roles to principals
- ✅ **Policy Enforcement** - Complex permission rules (all/any logic)
- ✅ **Scope Resolution** - Hierarchical permission inheritance

---

## Table of Contents

1. [Role Management](#role-management)
2. [Permission Checks](#permission-checks)
3. [Assignment Operations](#assignment-operations)
4. [Policy Engine](#policy-engine)
5. [API Reference](#api-reference)
6. [Code Examples](#code-examples)

---

## Role Management

### Creating Roles

Roles are named collections of permission tokens that can be assigned to principals.

#### System Roles

**System roles** are global, predefined roles available to all tenants.

```typescript
POST /rbac/roles
Content-Type: application/json

{
  "roleId": "invoice-manager",
  "name": "Invoice Manager",
  "description": "Full management access to invoices",
  "bindings": [
    "category:payments.module:invoice.feature:invoice.permission:view",
    "category:payments.module:invoice.feature:invoice.permission:create",
    "category:payments.module:invoice.feature:invoice.permission:edit",
    "category:payments.module:invoice.feature:invoice.permission:send"
  ]
}
```

**Code Example:**

```typescript
import { RbacService } from './rbac/rbac.service';

@Injectable()
export class RoleSetupService {
  constructor(private rbacService: RbacService) {}

  async createInvoiceManager() {
    await this.rbacService.createRole({
      roleId: 'invoice-manager',
      name: 'Invoice Manager',
      description: 'Full management access to invoices',
      bindings: [
        'category:payments.module:invoice.feature:invoice.permission:view',
        'category:payments.module:invoice.feature:invoice.permission:create',
        'category:payments.module:invoice.feature:invoice.permission:edit',
        'category:payments.module:invoice.feature:invoice.permission:send',
      ],
    });
  }
}
```

#### Tenant Roles

**Tenant roles** are custom roles created by organization or company admins.

```typescript
POST /rbac/roles/tenant
Content-Type: application/json

{
  "roleId": "acme-custom-role",
  "name": "ACME Custom Invoice Role",
  "description": "Custom role for ACME Corp",
  "ownerType": "organization",
  "ownerId": "org_acme_123",
  "bindings": [
    "category:payments.module:invoice.feature:invoice.permission:view",
    "category:payments.module:invoice.feature:invoice.permission:create"
  ]
}
```

### Updating Roles

```typescript
PUT /rbac/roles/{roleId}
Content-Type: application/json

{
  "name": "Updated Invoice Manager",
  "description": "Updated description",
  "bindings": [
    "category:payments.module:invoice.feature:invoice.permission:view",
    "category:payments.module:invoice.feature:invoice.permission:create",
    "category:payments.module:invoice.feature:invoice.permission:edit",
    "category:payments.module:invoice.feature:invoice.permission:delete",
    "category:payments.module:invoice.feature:invoice.permission:send"
  ]
}
```

**Important:** Updating a role automatically invalidates cached permissions for all principals assigned that role.

### Retrieving Roles

#### Get Single Role

```bash
GET /rbac/roles/{roleId}
```

**Response:**

```json
{
  "roleId": "invoice-manager",
  "name": "Invoice Manager",
  "description": "Full management access to invoices",
  "bindings": [
    "category:payments.module:invoice.feature:invoice.permission:view",
    "category:payments.module:invoice.feature:invoice.permission:create"
  ],
  "isSystemRole": true,
  "createdAt": "2025-01-01T00:00:00Z",
  "updatedAt": "2025-01-15T00:00:00Z"
}
```

#### List Roles

```bash
# List all system roles
GET /rbac/roles?systemOnly=true

# List roles for specific tenant
GET /rbac/roles?ownerType=organization&ownerId=org_123

# Search roles by name
GET /rbac/roles?search=invoice
```

### Deleting Roles

```bash
DELETE /rbac/roles/{roleId}
```

**Note:** You cannot delete a role that has active assignments. Revoke all assignments first.

---

## Permission Checks

### Single Permission Check

Check if a principal has access to a specific resource or permission.

```typescript
POST /rbac/check-access
Content-Type: application/json

{
  "principalType": "user",
  "principalId": "usr_john_doe_123",
  "scopeChain": [
    { "scopeType": "location", "scopeId": "loc_dallas_456" },
    { "scopeType": "company", "scopeId": "comp_acme_789" },
    { "scopeType": "global" }
  ],
  "resource": "btn.invoice.invoice.create"
}
```

**Response:**

```json
{
  "allow": true,
  "matched": [
    "category:payments.module:invoice.feature:invoice.permission:create"
  ],
  "component": {
    "componentId": "btn.invoice.invoice.create",
    "componentType": "button",
    "permissions": {
      "any": ["category:payments.module:invoice.feature:invoice.permission:create"]
    }
  }
}
```

**Code Example:**

```typescript
const result = await this.rbacService.checkAccess({
  principalType: 'user',
  principalId: 'usr_john_doe_123',
  scopeChain: [
    { scopeType: 'location', scopeId: 'loc_dallas_456' },
    { scopeType: 'company', scopeId: 'comp_acme_789' },
    { scopeType: 'global' },
  ],
  resource: 'btn.invoice.invoice.create',
});

if (result.allow) {
  // User can create invoices
} else {
  throw new ForbiddenException('Insufficient permissions');
}
```

### Bulk Permission Check

Check multiple permissions in a single request. **Optimized for UI hydration.**

```typescript
POST /rbac/check-access/bulk
Content-Type: application/json

{
  "principalType": "user",
  "principalId": "usr_john_doe_123",
  "scopeChain": [
    { "scopeType": "location", "scopeId": "loc_dallas_456" }
  ],
  "resources": [
    "nav.payments.invoices",
    "tab.invoice.invoice",
    "btn.invoice.invoice.create",
    "btn.invoice.invoice.edit",
    "btn.invoice.invoice.delete",
    "btn.invoice.invoice.send"
  ]
}
```

**Response:**

```json
{
  "results": {
    "nav.payments.invoices": {
      "allow": true,
      "matched": ["category:payments.module:invoice.feature:invoice.permission:view"]
    },
    "tab.invoice.invoice": {
      "allow": true,
      "matched": ["category:payments.module:invoice.feature:invoice.permission:view"]
    },
    "btn.invoice.invoice.create": {
      "allow": true,
      "matched": ["category:payments.module:invoice.feature:invoice.permission:create"]
    },
    "btn.invoice.invoice.edit": {
      "allow": false,
      "matched": []
    },
    "btn.invoice.invoice.delete": {
      "allow": false,
      "matched": []
    },
    "btn.invoice.invoice.send": {
      "allow": true,
      "matched": ["category:payments.module:invoice.feature:invoice.permission:send"]
    }
  }
}
```

**Code Example:**

```typescript
const results = await this.rbacService.checkAccessBulk({
  principalType: 'user',
  principalId: userId,
  scopeChain: buildScopeChain(locationId, companyId),
  resources: [
    'nav.payments.invoices',
    'btn.invoice.invoice.create',
    'btn.invoice.invoice.edit',
  ],
});

// Filter UI components based on permissions
const allowedComponents = Object.entries(results.results)
  .filter(([_, result]) => result.allow)
  .map(([componentId]) => componentId);
```

### Direct Permission Check

Check raw permission tokens directly (without component mapping).

```typescript
POST /rbac/check-permission
Content-Type: application/json

{
  "principalType": "user",
  "principalId": "usr_123",
  "scopeChain": [{ "scopeType": "location", "scopeId": "loc_456" }],
  "permission": "category:payments.module:invoice.feature:invoice.permission:create"
}
```

---

## Assignment Operations

### Grant Role to Principal

Assign a role to a user, service, or API key at a specific scope.

```typescript
POST /rbac/roles/grant
Content-Type: application/json

{
  "principalType": "user",
  "principalId": "usr_john_doe_123",
  "scopeType": "location",
  "scopeId": "loc_dallas_456",
  "roleId": "invoice-manager"
}
```

**Code Example:**

```typescript
await this.rbacService.grantRole({
  principalType: 'user',
  principalId: 'usr_john_doe_123',
  scopeType: 'location',
  scopeId: 'loc_dallas_456',
  roleId: 'invoice-manager',
});
```

### Grant Direct Permissions

Grant specific permissions without a role (for fine-grained control).

```typescript
POST /rbac/roles/grant
Content-Type: application/json

{
  "principalType": "user",
  "principalId": "usr_contractor_999",
  "scopeType": "location",
  "scopeId": "loc_dallas_456",
  "directPermissions": [
    "category:payments.module:invoice.feature:invoice.permission:view",
    "category:payments.module:invoice.feature:invoice.permission:create"
  ]
}
```

### Revoke Role from Principal

```typescript
POST /rbac/roles/revoke
Content-Type: application/json

{
  "principalType": "user",
  "principalId": "usr_john_doe_123",
  "scopeType": "location",
  "scopeId": "loc_dallas_456",
  "roleId": "invoice-manager"
}
```

### List Assignments

```bash
# Get all assignments for a principal
GET /rbac/assignments?principalType=user&principalId=usr_123

# Get assignments for a principal at specific scope
GET /rbac/assignments?principalType=user&principalId=usr_123&scopeType=location&scopeId=loc_456

# Get all assignments for a role
GET /rbac/assignments?roleId=invoice-manager
```

**Response:**

```json
{
  "assignments": [
    {
      "assignmentId": "asgn_xyz",
      "principalType": "user",
      "principalId": "usr_123",
      "scopeType": "location",
      "scopeId": "loc_456",
      "roleId": "invoice-manager",
      "directPermissions": [],
      "grantedAt": "2025-01-01T00:00:00Z",
      "grantedBy": "usr_admin"
    }
  ]
}
```

### Get All Permissions for Principal

Retrieve all effective permissions for a principal at a scope.

```bash
GET /rbac/principals/{principalType}/{principalId}/permissions?scopeType=location&scopeId=loc_456
```

**Response:**

```json
{
  "tokens": [
    "category:payments.module:invoice.feature:invoice.permission:view",
    "category:payments.module:invoice.feature:invoice.permission:create",
    "category:payments.module:invoice.feature:invoice.permission:send"
  ],
  "breakdown": {
    "fromRoles": {
      "invoice-manager": [
        "category:payments.module:invoice.feature:invoice.permission:view",
        "category:payments.module:invoice.feature:invoice.permission:create"
      ]
    },
    "fromDirectAssignments": [
      "category:payments.module:invoice.feature:invoice.permission:send"
    ]
  },
  "roles": [
    {
      "roleId": "invoice-manager",
      "name": "Invoice Manager"
    }
  ]
}
```

---

## Policy Engine

### Permission Rule Types

The policy engine supports two types of permission rules:

#### 1. ALL Rule

**All** permissions must be present for access.

```typescript
{
  "permissions": {
    "all": [
      "category:payments.module:core.feature:payments.permission:view",
      "category:payments.module:invoice.feature:invoice.permission:create"
    ]
  }
}
```

**Logic:** `permission1 AND permission2`

**Use Case:** Button that requires both module access AND specific feature permission.

#### 2. ANY Rule

**Any** of the permissions can grant access.

```typescript
{
  "permissions": {
    "any": [
      "category:payments.module:invoice.feature:invoice.permission:edit",
      "category:payments.module:invoice.feature:invoice.permission:manage"
    ]
  }
}
```

**Logic:** `permission1 OR permission2`

**Use Case:** Edit button that can be accessed by either "edit" or "manage" permission.

#### 3. Combined Rules

Both ALL and ANY rules can be combined.

```typescript
{
  "permissions": {
    "all": [
      "category:payments.module:core.feature:payments.permission:view"
    ],
    "any": [
      "category:payments.module:invoice.feature:invoice.permission:create",
      "category:payments.module:invoice.feature:invoice.permission:manage"
    ]
  }
}
```

**Logic:** `permission1 AND (permission2 OR permission3)`

**Use Case:** Requires module access AND either create or manage permission.

### Policy Evaluation Algorithm

```typescript
function evaluateAccess(
  userPermissions: string[],
  rules: { all?: string[]; any?: string[] }
): boolean {
  let allSatisfied = true;
  let anySatisfied = true;

  // Check ALL rule
  if (rules.all && rules.all.length > 0) {
    allSatisfied = rules.all.every((perm) => userPermissions.includes(perm));
  }

  // Check ANY rule
  if (rules.any && rules.any.length > 0) {
    anySatisfied = rules.any.some((perm) => userPermissions.includes(perm));
  } else if (!rules.any) {
    anySatisfied = true; // No ANY rule means automatically satisfied
  }

  return allSatisfied && anySatisfied;
}
```

### Wildcard Support

**Note:** Wildcards are NOT currently supported. Each permission must be explicitly defined.

```typescript
// ❌ Not supported
"category:payments.module:*.feature:*.permission:view"

// ✅ Correct
"category:payments.module:invoice.feature:invoice.permission:view"
"category:payments.module:orders.feature:orders.permission:view"
```

---

## API Reference

### Role Endpoints

| Method | Endpoint                     | Description          |
| ------ | ---------------------------- | -------------------- |
| POST   | `/rbac/roles`                | Create system role   |
| POST   | `/rbac/roles/tenant`         | Create tenant role   |
| GET    | `/rbac/roles`                | List roles           |
| GET    | `/rbac/roles/:roleId`        | Get role by ID       |
| PUT    | `/rbac/roles/:roleId`        | Update role          |
| DELETE | `/rbac/roles/:roleId`        | Delete role          |

### Assignment Endpoints

| Method | Endpoint                     | Description          |
| ------ | ---------------------------- | -------------------- |
| POST   | `/rbac/roles/grant`          | Grant role           |
| POST   | `/rbac/roles/revoke`         | Revoke role          |
| GET    | `/rbac/assignments`          | List assignments     |

### Permission Check Endpoints

| Method | Endpoint                           | Description              |
| ------ | ---------------------------------- | ------------------------ |
| POST   | `/rbac/check-access`               | Single permission check  |
| POST   | `/rbac/check-access/bulk`          | Bulk permission check    |
| POST   | `/rbac/check-permission`           | Direct permission check  |
| GET    | `/rbac/principals/:type/:id/permissions` | Get all permissions |

### Principal Endpoints

| Method | Endpoint                     | Description          |
| ------ | ---------------------------- | -------------------- |
| POST   | `/rbac/principals`           | Register principal   |
| GET    | `/rbac/principals`           | List principals      |
| GET    | `/rbac/principals/:type/:id` | Get principal by ID  |

---

## Code Examples

### Backend: Protect Endpoints with Guards

```typescript
import { Controller, Get, Post, UseGuards } from '@nestjs/common';
import { RbacGuard } from './rbac/rbac.guard';
import { RequirePermission } from './rbac/rbac.decorator';

@Controller('invoices')
@UseGuards(RbacGuard)
export class InvoicesController {
  @Get()
  @RequirePermission('category:payments.module:invoice.feature:invoice.permission:view')
  async listInvoices() {
    return this.invoicesService.findAll();
  }

  @Post()
  @RequirePermission('category:payments.module:invoice.feature:invoice.permission:create')
  async createInvoice(@Body() data: CreateInvoiceDto) {
    return this.invoicesService.create(data);
  }

  @Delete(':id')
  @RequirePermission('category:payments.module:invoice.feature:invoice.permission:delete')
  async deleteInvoice(@Param('id') id: string) {
    return this.invoicesService.delete(id);
  }
}
```

### Programmatic Permission Check

```typescript
import { Injectable } from '@nestjs/common';
import { RbacService } from './rbac/rbac.service';

@Injectable()
export class InvoiceService {
  constructor(private rbacService: RbacService) {}

  async sendInvoice(userId: string, invoiceId: string) {
    // Check permission before performing action
    const hasPermission = await this.rbacService.checkAccess({
      principalType: 'user',
      principalId: userId,
      scopeChain: [{ scopeType: 'location', scopeId: this.locationId }],
      resource: 'category:payments.module:invoice.feature:invoice.permission:send',
    });

    if (!hasPermission.allow) {
      throw new ForbiddenException('You cannot send invoices');
    }

    // Proceed with sending invoice
    await this.emailService.sendInvoice(invoiceId);
  }
}
```

### Setup Script: Batch Role Creation

```typescript
import { RbacService } from './rbac/rbac.service';

export async function setupPaymentsRoles(rbacService: RbacService) {
  const roles = [
    {
      roleId: 'payments-viewer',
      name: 'Payments Viewer',
      bindings: [
        'category:payments.module:payments-core.feature:payments.permission:view',
        'category:payments.module:invoice.feature:invoice.permission:view',
        'category:payments.module:payments-core.feature:orders.permission:view',
      ],
    },
    {
      roleId: 'payments-manager',
      name: 'Payments Manager',
      bindings: [
        'category:payments.module:payments-core.feature:payments.permission:view',
        'category:payments.module:invoice.feature:invoice.permission:view',
        'category:payments.module:invoice.feature:invoice.permission:create',
        'category:payments.module:invoice.feature:invoice.permission:edit',
        'category:payments.module:invoice.feature:invoice.permission:send',
      ],
    },
    {
      roleId: 'payments-admin',
      name: 'Payments Admin',
      bindings: [
        'category:payments.module:payments-core.feature:payments.permission:admin',
        'category:payments.module:invoice.feature:invoice.permission:admin',
      ],
    },
  ];

  for (const role of roles) {
    await rbacService.createRole(role);
    console.log(`Created role: ${role.name}`);
  }
}
```

---

## Best Practices

### 1. Role Naming Conventions

```typescript
// ✅ Good: Clear, hierarchical naming
'payments-viewer'
'payments-manager'
'payments-admin'

// ❌ Bad: Ambiguous or inconsistent
'pmt_view'
'manager'
'ADMIN_PAYMENTS'
```

### 2. Permission Granularity

**Balance between too broad and too narrow:**

```typescript
// ✅ Good: Appropriate granularity
'category:payments.module:invoice.feature:invoice.permission:view'
'category:payments.module:invoice.feature:invoice.permission:create'

// ❌ Too Broad: Single permission for everything
'category:payments.module:invoice.feature:invoice.permission:admin'

// ❌ Too Narrow: Over-specific permissions
'category:payments.module:invoice.feature:invoice.permission:view-list'
'category:payments.module:invoice.feature:invoice.permission:view-detail'
```

### 3. Scope Assignment Strategy

```typescript
// ✅ Grant at appropriate scope level
// Location-specific users → location scope
await grantRole('user', 'usr_123', 'location', 'loc_456', 'invoice-manager');

// Company-wide admins → company scope
await grantRole('user', 'usr_456', 'company', 'comp_789', 'payments-admin');

// Platform admins → global scope
await grantRole('user', 'usr_789', 'global', undefined, 'platform-admin');
```

### 4. Cache Invalidation

```typescript
// After role update, clear caches
await rbacService.updateRole(roleId, updatedBindings);
await cacheService.clearRoleCache(roleId);
await cacheService.clearAssignmentsForRole(roleId);
```

### 5. Error Handling

```typescript
try {
  const result = await rbacService.checkAccess({...});
  if (!result.allow) {
    throw new ForbiddenException('Insufficient permissions');
  }
} catch (error) {
  logger.error('RBAC check failed', { error, context });
  throw error;
}
```

---

## Next Steps

- **API Docs:** [[API Reference]] - Complete endpoint documentation
- **Frontend:** [[Frontend Integration]] - Vue3 components
- **Backend:** [[Backend Integration]] - NestJS guards and decorators
- **Examples:** [[Use Cases]] - Real-world implementation examples

---

## 💡 Key Takeaways

> **Roles simplify management:** Group related permissions into roles instead of granting individual permissions.

> **Bulk checks optimize performance:** Use bulk permission checks for UI hydration (50+ components in single request).

> **Scope chain enables flexibility:** Grant permissions at appropriate hierarchy level (location, company, org, global).

> **Policy engine supports complex rules:** Combine ALL and ANY logic for fine-grained access control.

---

_Last Updated: October 13, 2025_
_Maintained by: Daljeet Singh_

