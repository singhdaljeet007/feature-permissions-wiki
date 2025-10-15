# ✨ Best Practices

**Last Updated:** October 13, 2025
**Owner:** Daljeet Singh
**Status:** 🟢 Complete

---

## Overview

This guide provides best practices, patterns, and recommendations for implementing and maintaining the Feature Permissions Framework in your application.

---

## Table of Contents

1. [Permission Design](#permission-design)
2. [Role Management](#role-management)
3. [Performance Optimization](#performance-optimization)
4. [Security](#security)
5. [Testing](#testing)
6. [Monitoring](#monitoring)
7. [Maintenance](#maintenance)

---

## Permission Design

### 1. Consistent Naming Conventions

**✅ Good: Predictable, hierarchical structure**

```typescript
// Follow the standard format
'category:payments.module:invoice.feature:invoice.permission:view'
'category:crm.module:core.feature:contacts.permission:create'
'category:automation.module:workflows.feature:workflows.permission:publish'
```

**❌ Bad: Inconsistent or legacy formats**

```typescript
'payments_invoice_view'  // Underscores, not hierarchical
'invoice-view'           // Missing category/module context
'INVOICE_VIEW'           // All caps
```

### 2. Appropriate Granularity

**Balance between too broad and too narrow:**

```typescript
// ✅ Good: Appropriate level of detail
'category:payments.module:invoice.feature:invoice.permission:view'    // View invoices
'category:payments.module:invoice.feature:invoice.permission:create'  // Create invoices
'category:payments.module:invoice.feature:invoice.permission:edit'    // Edit invoices

// ❌ Too Broad: Everything in one permission
'category:payments.module:invoice.feature:invoice.permission:admin'   // Too much power

// ❌ Too Narrow: Over-specific permissions
'category:payments.module:invoice.feature:invoice.permission:view-list'
'category:payments.module:invoice.feature:invoice.permission:view-detail'
'category:payments.module:invoice.feature:invoice.permission:view-pdf'
```

### 3. Use Standard Access Levels

Stick to standard access levels for consistency:

```typescript
// Standard levels (use these first)
view      // Read-only
create    // Add new items
edit      // Modify existing
delete    // Remove items
manage    // Combined create/edit/delete
admin     // Full administrative access

// Special levels (use when needed)
send      // Send emails, invoices
publish   // Publish workflows, websites
execute   // Run operations
export    // Export data
import    // Import data
```

### 4. Group Related Permissions

```typescript
// ✅ Good: Logical grouping in roles
const invoiceManagerRole = {
  roleId: 'invoice-manager',
  bindings: [
    // View is base requirement
    'category:payments.module:invoice.feature:invoice.permission:view',
    // Create/edit/send are related operations
    'category:payments.module:invoice.feature:invoice.permission:create',
    'category:payments.module:invoice.feature:invoice.permission:edit',
    'category:payments.module:invoice.feature:invoice.permission:send',
  ],
};

// ❌ Bad: Unrelated permissions mixed
const confusedRole = {
  roleId: 'confused-role',
  bindings: [
    'category:payments.module:invoice.feature:invoice.permission:view',
    'category:marketing.module:social.feature:social.permission:publish',  // Unrelated
    'category:automation.module:workflows.feature:workflows.permission:admin',  // Unrelated
  ],
};
```

---

## Role Management

### 1. Role Hierarchy

Create roles at appropriate hierarchy levels:

```typescript
// ✅ Good: Clear hierarchy
Basic User → Editor → Manager → Admin

// Basic
'user-basic'         // View only
// Editor
'user-editor'        // View + Create + Edit
// Manager
'user-manager'       // View + Create + Edit + Delete
// Admin
'user-admin'         // Full control
```

### 2. Composition Over Inheritance

Use small, focused roles that can be combined:

```typescript
// ✅ Good: Composable roles
const roles = {
  'invoice-viewer': ['invoice:view'],
  'invoice-creator': ['invoice:create'],
  'invoice-editor': ['invoice:edit'],
};

// Assign multiple roles to user
await grantRole(userId, 'invoice-viewer');
await grantRole(userId, 'invoice-creator');

// ❌ Bad: Monolithic role
const megaRole = {
  'super-role': [
    ...allInvoicePermissions,
    ...allCRMPermissions,
    ...allWorkflowPermissions,
  ],
};
```

### 3. Least Privilege Principle

Grant minimum permissions needed:

```typescript
// ✅ Good: Grant only what's needed
// Support rep needs to view contacts and conversations
await grantRole(userId, 'support-rep', {
  bindings: [
    'category:crm.module:core.feature:contacts.permission:view',
    'category:crm.module:core.feature:conversations.permission:view',
    'category:crm.module:core.feature:conversations.permission:create',
  ],
});

// ❌ Bad: Grant admin to everyone
await grantRole(userId, 'platform-admin'); // Too much access
```

### 4. Tenant-Specific vs System Roles

```typescript
// ✅ System roles for common patterns
await createRole({
  roleId: 'invoice-manager',  // Available to all tenants
  name: 'Invoice Manager',
  isSystemRole: true,
  bindings: [...],
});

// ✅ Tenant roles for unique needs
await createTenantRole({
  roleId: 'acme-custom-billing',  // Only for ACME Corp
  name: 'ACME Custom Billing Role',
  ownerType: 'company',
  ownerId: 'comp_acme_123',
  bindings: [...],
});
```

---

## Performance Optimization

### 1. Bulk Permission Checks

**Always prefer bulk checks over individual checks:**

```typescript
// ✅ Good: Single bulk request
const componentIds = [
  'nav.payments.invoices',
  'tab.invoice.invoice',
  'btn.invoice.invoice.create',
  'btn.invoice.invoice.edit',
  'btn.invoice.invoice.delete',
];

const results = await rbacService.checkAccessBulk({
  principalType: 'user',
  principalId: userId,
  scopeChain,
  resources: componentIds,
});

// ❌ Bad: Multiple individual requests (N+1 problem)
for (const componentId of componentIds) {
  const result = await rbacService.checkAccess({
    principalType: 'user',
    principalId: userId,
    scopeChain,
    resource: componentId,
  });
}
```

### 2. Client-Side Caching

```typescript
// ✅ Good: Cache permission results
const permissionCache = new Map<string, {
  result: boolean;
  expiry: number;
}>();

const CACHE_TTL = 5 * 60 * 1000; // 5 minutes

function getCachedPermission(componentId: string): boolean | null {
  const cached = permissionCache.get(componentId);
  if (!cached || Date.now() > cached.expiry) {
    return null;
  }
  return cached.result;
}

function setCachedPermission(componentId: string, result: boolean) {
  permissionCache.set(componentId, {
    result,
    expiry: Date.now() + CACHE_TTL,
  });
}
```

### 3. Lazy Loading Components

```typescript
// ✅ Good: Load on demand
function InvoicePage() {
  const [actions, setActions] = useState([]);

  // Load navigation immediately
  useEffect(() => {
    loadNavigationPermissions();
  }, []);

  // Load actions when tab is opened
  function onTabActivate() {
    loadActionPermissions();
  }
}

// ❌ Bad: Load everything upfront
function InvoicePage() {
  useEffect(() => {
    // Loading 200+ components unnecessarily
    loadAllPermissions();
  }, []);
}
```

### 4. Server-Side Caching Configuration

```typescript
// Redis cache configuration
const cacheConfig = {
  permissionCheck: { ttl: 300 },      // 5 minutes
  bulkCheck: { ttl: 600 },            // 10 minutes
  roleDefinition: { ttl: 1800 },      // 30 minutes
  componentRegistry: { ttl: 3600 },   // 60 minutes
  principalPermissions: { ttl: 600 }, // 10 minutes
};
```

---

## Security

### 1. Token Storage

```typescript
// ✅ Good: Secure token storage
// Refresh token in httpOnly cookie
document.cookie = `refreshToken=${token}; HttpOnly; Secure; SameSite=Strict`;

// Access token in memory or short-lived localStorage
const accessToken = localStorage.getItem('accessToken');

// ❌ Bad: Refresh token in localStorage (vulnerable to XSS)
localStorage.setItem('refreshToken', token); // DON'T DO THIS
```

### 2. JWT Secret Management

```bash
# ✅ Good: Use environment variables with strong secrets
JWT_ACCESS_SECRET=your_strong_64_byte_hex_secret_here
JWT_REFRESH_SECRET=your_strong_64_byte_hex_refresh_secret_here

# Generate secrets
node -e "console.log(require('crypto').randomBytes(64).toString('hex'))"

# ❌ Bad: Hardcoded secrets
const jwtSecret = 'mysecret123'; // DON'T DO THIS
```

### 3. Rate Limiting

```typescript
// ✅ Good: Rate limit sensitive endpoints
@UseGuards(ThrottlerGuard)
@Throttle(5, 60) // 5 requests per 60 seconds
@Post('auth/token')
async generateToken() {
  // ...
}

// ✅ Good: Different limits for different endpoints
@Throttle(100, 60) // More permissive for checks
@Post('check-access')
async checkAccess() {
  // ...
}
```

### 4. Input Validation

```typescript
// ✅ Good: Validate permission tokens
function validatePermissionToken(token: string): boolean {
  const pattern = /^category:[a-z-]+\.module:[a-z-]+\.feature:[a-z-]+\.permission:[a-z-]+$/;
  return pattern.test(token);
}

// ✅ Good: Validate scope chain
function validateScopeChain(scopeChain: ScopeChain[]): boolean {
  const validTypes = ['global', 'organization', 'company', 'location'];
  return scopeChain.every((scope) =>
    validTypes.includes(scope.scopeType) &&
    (scope.scopeType === 'global' || scope.scopeId)
  );
}
```

### 5. Audit Logging

```typescript
// ✅ Good: Log permission changes
async function grantRoleWithAudit(params: GrantRoleParams, performedBy: string) {
  await rbacService.grantRole(params);
  
  await auditLog.log({
    eventType: 'permission_grant',
    principalId: params.principalId,
    roleId: params.roleId,
    scopeId: params.scopeId,
    performedBy,
    timestamp: new Date(),
  });
}

// ✅ Good: Log denied access attempts
if (!hasPermission) {
  await auditLog.log({
    eventType: 'access_denied',
    principalId: userId,
    resource: resourceId,
    timestamp: new Date(),
  });
  throw new ForbiddenException('Access denied');
}
```

---

## Testing

### 1. Unit Tests for Permission Checks

```typescript
describe('InvoiceController', () => {
  it('should allow user with view permission', async () => {
    jest.spyOn(rbacService, 'checkAccess').mockResolvedValue({
      allow: true,
      matched: ['category:payments.module:invoice.feature:invoice.permission:view'],
    });

    const result = await controller.findAll();
    expect(result).toBeDefined();
  });

  it('should deny user without permission', async () => {
    jest.spyOn(rbacService, 'checkAccess').mockResolvedValue({
      allow: false,
      matched: [],
    });

    await expect(controller.findAll()).rejects.toThrow(ForbiddenException);
  });
});
```

### 2. E2E Tests for Role Workflows

```typescript
describe('Role Assignment Workflow (e2e)', () => {
  it('should grant role and allow access', async () => {
    // 1. Create role
    await request(app.getHttpServer())
      .post('/rbac/roles')
      .send({
        roleId: 'test-role',
        bindings: ['category:payments.module:invoice.feature:invoice.permission:view'],
      })
      .expect(201);

    // 2. Grant role to user
    await request(app.getHttpServer())
      .post('/rbac/roles/grant')
      .send({
        principalType: 'user',
        principalId: 'test_user',
        scopeType: 'location',
        scopeId: 'test_loc',
        roleId: 'test-role',
      })
      .expect(200);

    // 3. Verify access
    const { body } = await request(app.getHttpServer())
      .post('/rbac/check-access')
      .send({
        principalType: 'user',
        principalId: 'test_user',
        scopeChain: [{ scopeType: 'location', scopeId: 'test_loc' }],
        resource: 'category:payments.module:invoice.feature:invoice.permission:view',
      })
      .expect(200);

    expect(body.allow).toBe(true);
  });
});
```

### 3. Frontend Permission Tests

```typescript
describe('PermissionButton', () => {
  it('should render button when permission granted', async () => {
    jest.spyOn(permissionsService, 'checkAccess').mockResolvedValue(true);

    const { getByText } = render(
      <PermissionButton
        componentId="btn.invoice.invoice.create"
        label="Create Invoice"
        onClick={mockHandler}
      />
    );

    await waitFor(() => {
      expect(getByText('Create Invoice')).toBeInTheDocument();
    });
  });

  it('should hide button when permission denied', async () => {
    jest.spyOn(permissionsService, 'checkAccess').mockResolvedValue(false);

    const { queryByText } = render(
      <PermissionButton
        componentId="btn.invoice.invoice.create"
        label="Create Invoice"
        onClick={mockHandler}
      />
    );

    await waitFor(() => {
      expect(queryByText('Create Invoice')).not.toBeInTheDocument();
    });
  });
});
```

---

## Monitoring

### 1. Key Metrics to Track

```typescript
// Performance metrics
- Permission check latency (p50, p95, p99)
- Cache hit rate
- Database query time
- Token generation rate

// Business metrics
- Permission checks per second
- Denied access attempts
- Most used permissions
- Role assignment frequency

// Health metrics
- Service uptime
- Redis connectivity
- Firestore connectivity
- Error rate
```

### 2. Structured Logging

```typescript
// ✅ Good: Structured logs with context
logger.info('Permission check completed', {
  principalId: userId,
  resource: componentId,
  result: 'allow',
  latency: 5,
  cacheHit: true,
  timestamp: new Date().toISOString(),
});

// ❌ Bad: Unstructured logs
logger.info(`User ${userId} checked ${componentId}: allow`);
```

### 3. Alerting

```typescript
// Set up alerts for:
- Cache hit rate < 80%
- Average latency > 100ms
- Error rate > 1%
- Denied access attempts spike
- Token refresh failures
```

### 4. Dashboard Metrics

```typescript
// Create dashboards for:
- Real-time permission checks per second
- Cache hit rate over time
- Top denied resources
- User permission distribution
- Role usage statistics
```

---

## Maintenance

### 1. Regular Cache Invalidation

```typescript
// ✅ Good: Clear cache after role updates
async function updateRole(roleId: string, bindings: string[]) {
  await rbacService.updateRole(roleId, bindings);
  await cacheService.clearRoleCache(roleId);
  await cacheService.clearAssignmentsForRole(roleId);
}

// ✅ Good: Scheduled cache cleanup
cron.schedule('0 */6 * * *', async () => {
  // Clear stale cache entries every 6 hours
  await cacheService.clearStaleEntries();
});
```

### 2. Permission Audits

```typescript
// ✅ Good: Periodic permission audits
async function auditPermissions() {
  // Find users with excessive permissions
  const adminUsers = await rbacService.findUsersWithRole('platform-admin');
  
  // Find unused permissions
  const usageStats = await analyticsService.getPermissionUsage(30); // 30 days
  const unusedPermissions = permissions.filter(
    (p) => !usageStats[p] || usageStats[p] < 10
  );

  // Report findings
  await reportingService.generateAuditReport({
    adminUsers,
    unusedPermissions,
    date: new Date(),
  });
}
```

### 3. Role Cleanup

```typescript
// ✅ Good: Remove unused roles
async function cleanupUnusedRoles() {
  const allRoles = await rbacService.listRoles();
  
  for (const role of allRoles) {
    const assignmentCount = await rbacService.countAssignments(role.roleId);
    
    if (assignmentCount === 0 && !role.isSystemRole) {
      logger.info(`Removing unused role: ${role.roleId}`);
      await rbacService.deleteRole(role.roleId);
    }
  }
}
```

### 4. Documentation

```typescript
// ✅ Good: Document custom roles and permissions
/**
 * Custom role for ACME Corp billing department
 * 
 * Grants:
 * - Full invoice management
 * - View-only contact access
 * - Order refund capability
 * 
 * Created: 2025-01-15
 * Owner: billing-team@acme.com
 * Review: Quarterly
 */
const acmeBillingRole = {
  roleId: 'acme-billing-specialist',
  // ...
};
```

---

## Anti-Patterns to Avoid

### ❌ 1. Permission Checks in UI Only

```typescript
// ❌ Bad: Only checking permissions in frontend
function DeleteButton() {
  const canDelete = useHasPermission('btn.delete');
  if (!canDelete) return null;
  return <button onClick={deleteItem}>Delete</button>;
}

// API endpoint has no protection!
@Delete(':id')
async delete(@Param('id') id: string) {
  return this.service.delete(id); // Anyone can call this!
}

// ✅ Good: Check in both frontend AND backend
@Delete(':id')
@UseGuards(RbacGuard)
@RequirePermission('category:...:delete')
async delete(@Param('id') id: string) {
  return this.service.delete(id);
}
```

### ❌ 2. Hardcoded Permission Checks

```typescript
// ❌ Bad: Hardcoded permission checks
if (user.role === 'admin' || user.permissions.includes('invoice:delete')) {
  await this.deleteInvoice(id);
}

// ✅ Good: Use RBAC service
const hasPermission = await rbacService.checkAccess({
  principalType: 'user',
  principalId: user.id,
  scopeChain: user.scopeChain,
  resource: 'category:payments.module:invoice.feature:invoice.permission:delete',
});

if (hasPermission.allow) {
  await this.deleteInvoice(id);
}
```

### ❌ 3. Too Many Direct Permission Grants

```typescript
// ❌ Bad: Granting permissions individually
await grantDirectPermissions(userId, ['perm1', 'perm2', 'perm3', ...]);

// ✅ Good: Use roles for common patterns
await createRole({
  roleId: 'standard-user',
  bindings: ['perm1', 'perm2', 'perm3', ...],
});

await grantRole(userId, 'standard-user');
```

---

## Next Steps

- **Use Cases:** [[Use Cases]] - Real-world implementation examples
- **Implementation:** [[Implementation Guide]] - Step-by-step setup
- **API Reference:** [[API Reference]] - Complete endpoint documentation
- **Troubleshooting:** [[Troubleshooting]] - Common issues

---

## 💡 Key Takeaways

> **Always check permissions server-side:** Frontend checks are for UX only, not security.

> **Use bulk checks:** Minimize API calls by checking multiple permissions at once.

> **Cache aggressively:** Client and server-side caching dramatically improves performance.

> **Audit regularly:** Periodic audits catch permission creep and unused roles.

> **Test thoroughly:** Unit and E2E tests ensure permissions work as expected.

---

_Last Updated: October 13, 2025_
_Maintained by: Daljeet Singh_

