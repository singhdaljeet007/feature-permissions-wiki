# Hierarchical Permission System

## Overview

The hierarchical permission system allows you to grant access at different levels of the permission hierarchy (category, module, or feature), reducing the complexity of managing permissions and making role definitions more maintainable.

## Motivation

Previously, to grant a user full access to the "payments" category, you would need to assign 26+ individual permission tokens:

```
category:payments.module:payments-core.feature:payments.permission:view
category:payments.module:payments-core.feature:orders.permission:view
category:payments.module:payments-core.feature:orders.permission:create
category:payments.module:payments-core.feature:orders.permission:edit
... (22 more tokens)
```

With the hierarchical permission system, you can now achieve the same result with a **single token**:

```
category:payments.permission:admin
```

This reduces complexity by **96%** while maintaining the same level of access control.

## Permission Token Formats

The system supports three levels of permission tokens:

### 1. Category-Level Permissions

**Format:** `category:{categoryId}.permission:{access}`

**Example:** `category:payments.permission:admin`

**Grants access to:** All modules and features within the category

**Use case:** When a user needs full access to an entire category (e.g., all payment features)

```typescript
// Example: Location payment administrator
const roleTokens = ['category:payments.permission:admin']

// This single token grants access to:
// - category:payments.module:payments-core.feature:orders.permission:*
// - category:payments.module:payments-core.feature:subscriptions.permission:*
// - category:payments.module:invoice.feature:invoice.permission:*
// - ... all other payment features
```

### 2. Module-Level Permissions

**Format:** `category:{categoryId}.module:{moduleId}.permission:{access}`

**Example:** `category:payments.module:invoice.permission:admin`

**Grants access to:** All features within the specified module

**Use case:** When a user needs access to a specific module but not the entire category

```typescript
// Example: Invoice specialist
const roleTokens = ['category:payments.module:invoice.permission:admin']

// This grants access to:
// - category:payments.module:invoice.feature:invoice.permission:view
// - category:payments.module:invoice.feature:invoice.permission:edit
// - category:payments.module:invoice.feature:invoice.permission:delete
// - category:payments.module:invoice.feature:invoice.permission:admin

// But NOT to:
// - category:payments.module:payments-core.feature:orders.permission:*
```

### 3. Feature-Level Permissions

**Format:** `category:{categoryId}.module:{moduleId}.feature:{featureId}.permission:{access}`

**Example:** `category:payments.module:payments-core.feature:orders.permission:view`

**Grants access to:** Specific feature only

**Use case:** When a user needs granular access to a specific feature

```typescript
// Example: Order viewer (no edit access)
const roleTokens = [
  'category:payments.module:payments-core.feature:orders.permission:view',
]

// This grants access ONLY to:
// - category:payments.module:payments-core.feature:orders.permission:view

// But NOT to:
// - category:payments.module:payments-core.feature:orders.permission:edit
// - category:payments.module:payments-core.feature:subscriptions.permission:view
```

## Permission Hierarchy

Permissions follow a hierarchy from highest to lowest access level:

```
admin (1000)     ← Full control, grants all permissions below
  ↓
manage (900)     ← Management access, grants all permissions below
  ↓
delete (800)     ← Can delete, grants all permissions below
  ↓
create (700)     ← Can create, grants all permissions below
  ↓
edit (600)       ← Can edit, grants all permissions below
  ↓
refund (550)     ← Can refund (payments-specific)
  ↓
cancel (540)     ← Can cancel (subscriptions-specific)
  ↓
view (100)       ← Read-only access
```

**Important:** Higher permissions automatically grant lower permissions:

- `admin` grants `manage`, `delete`, `edit`, and `view`
- `edit` grants `view` but NOT `delete` or `admin`
- `view` does NOT grant any higher permissions

### Examples

```typescript
// Admin permission grants all lower permissions
'category:payments.permission:admin'
// ✓ Grants: view, edit, delete, manage, admin

// Manage permission grants some lower permissions
'category:payments.permission:manage'
// ✓ Grants: view, edit, delete, manage
// ✗ Does NOT grant: admin

// View permission does not grant higher permissions
'category:payments.permission:view'
// ✓ Grants: view
// ✗ Does NOT grant: edit, delete, manage, admin
```

## How Hierarchical Matching Works

When checking if a user has access to a resource, the system checks if any of their granted tokens provide access through the hierarchy:

### Example 1: Category-Level Access

```typescript
// User has category-level admin access
const grantedTokens = ['category:payments.permission:admin']

// User requests access to a specific feature
const requiredToken =
  'category:payments.module:payments-core.feature:orders.permission:edit'

// Result: ✓ ALLOWED
// Reason: Category-level admin grants access to all features in that category
```

### Example 2: Module-Level Access

```typescript
// User has module-level admin access
const grantedTokens = ['category:payments.module:invoice.permission:admin']

// User requests access to a feature in the same module
const requiredToken =
  'category:payments.module:invoice.feature:invoice.permission:view'

// Result: ✓ ALLOWED
// Reason: Module-level admin grants access to all features in that module

// User requests access to a feature in a different module
const requiredToken2 =
  'category:payments.module:payments-core.feature:orders.permission:view'

// Result: ✗ DENIED
// Reason: Module-level token only grants access within its own module
```

### Example 3: Feature-Level Access

```typescript
// User has feature-level view access
const grantedTokens = [
  'category:payments.module:payments-core.feature:orders.permission:view',
]

// User requests view access to the same feature
const requiredToken =
  'category:payments.module:payments-core.feature:orders.permission:view'

// Result: ✓ ALLOWED
// Reason: Exact match

// User requests edit access to the same feature
const requiredToken2 =
  'category:payments.module:payments-core.feature:orders.permission:edit'

// Result: ✗ DENIED
// Reason: View permission does not grant edit permission
```

## Real-World Use Cases

### Use Case 1: Location Payments Administrator

**Requirement:** A location needs a custom role that has full access to all payment features.

**Old Approach:**

```typescript
const roleBindings = [
  'category:payments.module:payments-core.feature:payments.permission:view',
  'category:payments.module:payments-core.feature:orders.permission:view',
  'category:payments.module:payments-core.feature:orders.permission:create',
  // ... 23 more tokens
]
// Total: 26 tokens
```

**New Approach:**

```typescript
const roleBindings = ['category:payments.permission:admin']
// Total: 1 token (96% reduction!)
```

### Use Case 2: Mixed Access Levels

**Requirement:** A user needs:

- Full access to payments
- View-only access to marketing
- Admin access to support tickets only

**Solution:**

```typescript
const roleBindings = [
  'category:payments.permission:admin',
  'category:marketing.permission:view',
  'category:support.module:tickets.permission:admin',
]
// Total: 3 tokens instead of 50+
```

### Use Case 3: Invoice Specialist

**Requirement:** A user manages invoices but should not have access to other payment features.

**Solution:**

```typescript
const roleBindings = ['category:payments.module:invoice.permission:admin']
// Grants access to:
// ✓ All invoice features (view, edit, delete, admin)
// ✗ Orders, subscriptions, products, etc.
```

### Use Case 4: Payment Reporting

**Requirement:** A user needs to view all payment data for reporting but cannot modify anything.

**Solution:**

```typescript
const roleBindings = ['category:payments.permission:view']
// Grants access to:
// ✓ View all payment data (orders, transactions, subscriptions, etc.)
// ✗ Cannot edit, delete, or create anything
```

## Migration Guide

### Migrating Existing Roles

If you have existing roles with many feature-level tokens, you can simplify them:

#### Step 1: Identify the Pattern

Look at the permission tokens in a role:

```typescript
// Current role bindings
const currentBindings = [
  'category:payments.module:payments-core.feature:orders.permission:view',
  'category:payments.module:payments-core.feature:orders.permission:edit',
  'category:payments.module:payments-core.feature:subscriptions.permission:view',
  'category:payments.module:payments-core.feature:subscriptions.permission:edit',
  // ... more tokens
]
```

#### Step 2: Determine the Highest Common Level

- **All in same category with same permission?** → Use category-level token
- **All in same module with same permission?** → Use module-level token
- **Mixed permissions or modules?** → Keep as-is or use multiple hierarchical tokens

#### Step 3: Replace with Hierarchical Token

```typescript
// Before: 15+ feature-level tokens
const oldBindings = [
  'category:payments.module:payments-core.feature:orders.permission:view',
  'category:payments.module:payments-core.feature:orders.permission:edit',
  // ... 13 more tokens
]

// After: 1 module-level token
const newBindings = ['category:payments.module:payments-core.permission:edit']
```

#### Step 4: Test and Verify

Use the RBAC API to verify the new role provides the same access:

```bash
# Check permissions for a user
curl -X POST /rbac/check-access-bulk \
  -H "Content-Type: application/json" \
  -d '{
    "principalType": "user",
    "principalId": "user123",
    "scopeChain": [{"scopeType": "location", "scopeId": "loc123"}],
    "resources": [
      "category:payments.module:payments-core.feature:orders.permission:view",
      "category:payments.module:payments-core.feature:orders.permission:edit"
    ]
  }'
```

## API Usage

### Checking Access with Hierarchical Permissions

The RBAC service automatically handles hierarchical matching:

```typescript
import { RbacService } from './rbac/rbac.service'

// Inject RbacService in your controller/service
constructor(private rbacService: RbacService) {}

async checkUserAccess() {
  // User has: category:payments.permission:admin

  const result = await this.rbacService.checkAccess({
    principalType: 'user',
    principalId: 'user123',
    scopeChain: [
      { scopeType: 'location', scopeId: 'loc123' }
    ],
    resource: 'category:payments.module:payments-core.feature:orders.permission:edit'
  })

  // result.allow = true
  // result.matched = ['category:payments.permission:admin']
}
```

### Bulk Access Checking

```typescript
const results = await this.rbacService.checkAccessBulk({
  principalType: 'user',
  principalId: 'user123',
  scopeChain: [{ scopeType: 'location', scopeId: 'loc123' }],
  resources: [
    'category:payments.module:payments-core.feature:orders.permission:view',
    'category:payments.module:payments-core.feature:orders.permission:edit',
    'category:payments.module:invoice.feature:invoice.permission:admin',
  ],
})

// results = {
//   'category:payments.module:payments-core.feature:orders.permission:view': {
//     allow: true,
//     matched: ['category:payments.permission:admin']
//   },
//   'category:payments.module:payments-core.feature:orders.permission:edit': {
//     allow: true,
//     matched: ['category:payments.permission:admin']
//   },
//   'category:payments.module:invoice.feature:invoice.permission:admin': {
//     allow: true,
//     matched: ['category:payments.permission:admin']
//   }
// }
```

## Best Practices

### 1. Use the Highest Appropriate Level

- If a user needs access to an entire category → Use category-level token
- If a user needs access to a specific module → Use module-level token
- If a user needs granular access → Use feature-level token

### 2. Prefer Higher Permissions for Broader Roles

```typescript
// Good: Simple and maintainable
const adminRole = {
  roleId: 'location-payments-admin',
  bindings: ['category:payments.permission:admin'],
}

// Avoid: Unnecessary complexity
const adminRole = {
  roleId: 'location-payments-admin',
  bindings: [
    'category:payments.module:payments-core.permission:admin',
    'category:payments.module:invoice.permission:admin',
    // ... more module-level tokens
  ],
}
```

### 3. Mix Levels When Needed

```typescript
// Good: Mix levels for different access requirements
const customRole = {
  roleId: 'location-payment-specialist',
  bindings: [
    'category:payments.module:invoice.permission:admin', // Full invoice access
    'category:payments.module:payments-core.feature:orders.permission:view', // Only view orders
  ],
}
```

### 4. Document Permission Rationale

```typescript
const customRole = {
  roleId: 'location-reporting-viewer',
  name: 'Reporting Viewer',
  description:
    'View-only access to payments and analytics for reporting purposes',
  bindings: [
    'category:payments.permission:view',
    'category:analytics.permission:view',
  ],
}
```

## Backward Compatibility

The hierarchical permission system is **fully backward compatible** with existing permission tokens:

- Existing feature-level tokens continue to work as before
- No migration is required for existing roles
- You can mix old and new token formats in the same role
- Legacy tokens are validated alongside hierarchical tokens

```typescript
// This works perfectly fine - mixing formats
const mixedRole = {
  roleId: 'mixed-permissions',
  bindings: [
    // New hierarchical format
    'category:payments.permission:admin',

    // Old feature-level format (still works)
    'category:marketing.module:campaigns.feature:email.permission:view',
  ],
}
```

## Performance Considerations

The hierarchical matching system is designed to be efficient:

1. **Caching**: Results are cached to minimize repeated evaluations
2. **Short-circuit evaluation**: Matching stops at the first granted token
3. **Optimized regex**: Token parsing uses compiled regular expressions
4. **Minimal overhead**: Hierarchical matching adds negligible overhead to permission checks

## Testing

Comprehensive tests are provided in:

- `rbac-permission-matcher.spec.ts` - Unit tests for matching logic
- `hierarchical-permissions.integration.spec.ts` - Integration tests with real-world scenarios

Run tests:

```bash
npm test apps/feature-permissions/src/rbac/__tests__/
```

## Related Documentation

- [RBAC Architecture](./rbac/ARCHITECTURE.md)
- [API Reference](./rbac/API_GUIDE.md)
- [Migration Guide](./NAVIGATION_MIGRATION_GUIDE.md)

## Summary

The hierarchical permission system provides:

✅ **Simplified Role Management** - Reduce token count by up to 96%
✅ **Better Maintainability** - Easier to understand and modify roles
✅ **Flexible Access Control** - Mix different permission levels as needed
✅ **Backward Compatible** - Works with existing permissions
✅ **Performance Optimized** - Efficient matching with caching
✅ **Well Tested** - Comprehensive test coverage

Start using hierarchical permissions today to simplify your RBAC implementation!
