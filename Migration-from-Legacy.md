# 🔄 Migration from Legacy Permission System

**Last Updated:** October 13, 2025
**Owner:** Daljeet Singh
**Status:** 🟢 Complete

---

## Overview

This guide provides a comprehensive migration path from legacy boolean permission systems to the new Feature Permissions Framework.

### Migration Benefits

- ✅ **Granular Control** - Replace 50 boolean flags with 1,178 specific permissions
- ✅ **Dynamic UI** - Eliminate 14K-line hardcoded navigation files
- ✅ **Multi-Tenant** - Scope-based isolation (org → company → location)
- ✅ **Scalable** - Redis caching handles millions of checks/sec
- ✅ **Maintainable** - Database-driven, no code deployments for changes

---

## Table of Contents

1. [Legacy System Overview](#legacy-system-overview)
2. [Migration Strategy](#migration-strategy)
3. [Phase 1: Parallel Running](#phase-1-parallel-running)
4. [Phase 2: Data Migration](#phase-2-data-migration)
5. [Phase 3: Code Migration](#phase-3-code-migration)
6. [Phase 4: Cutover](#phase-4-cutover)
7. [Rollback Plan](#rollback-plan)

---

## Legacy System Overview

### Old Permission Model

```typescript
// Legacy: Boolean flags on user object
interface LegacyUser {
  id: string;
  // 50+ boolean permission flags
  canViewInvoices: boolean;
  canCreateInvoices: boolean;
  canEditInvoices: boolean;
  canDeleteInvoices: boolean;
  canViewContacts: boolean;
  canEditContacts: boolean;
  // ... 44 more flags
}

// Legacy permission check
if (user.canViewInvoices && user.canEditInvoices) {
  // Allow edit
}
```

### Problems with Legacy System

1. **Inflexible** - Adding new permissions requires schema changes
2. **Not Granular** - Cannot differentiate between "edit own" vs "edit all"
3. **Hardcoded** - Navigation and UI logic scattered across 200+ files
4. **No Scoping** - Cannot assign different permissions per location
5. **No Auditing** - No trail of who granted/revoked permissions

---

## Migration Strategy

### Overview

The migration follows a **phased, zero-downtime** approach:

```
Phase 1: Parallel Running (2 weeks)
  ├─ Deploy new RBAC system alongside legacy
  ├─ Create permission mappings
  └─ Test with pilot users

Phase 2: Data Migration (1 week)
  ├─ Map legacy flags to new permissions
  ├─ Create default roles
  └─ Migrate user permissions

Phase 3: Code Migration (3 weeks)
  ├─ Replace permission checks
  ├─ Migrate navigation
  └─ Update frontend components

Phase 4: Cutover (1 week)
  ├─ Enable new system for all users
  ├─ Monitor for issues
  └─ Deprecate legacy system
```

---

## Phase 1: Parallel Running

### Step 1: Deploy RBAC System

```typescript
// 1. Install RBAC module
npm install @ghl/rbac-module

// 2. Add to app.module.ts
import { RbacModule } from '@ghl/rbac-module';

@Module({
  imports: [
    RbacModule.forRoot({
      jwtSecret: process.env.JWT_ACCESS_SECRET,
      // ... config
    }),
  ],
})
export class AppModule {}
```

### Step 2: Create Permission Mapping

```typescript
// migration/permission-mapping.ts
export const LEGACY_TO_NEW_PERMISSION_MAP = {
  // Invoice permissions
  canViewInvoices: 'category:payments.module:invoice.feature:invoice.permission:view',
  canCreateInvoices: 'category:payments.module:invoice.feature:invoice.permission:create',
  canEditInvoices: 'category:payments.module:invoice.feature:invoice.permission:edit',
  canDeleteInvoices: 'category:payments.module:invoice.feature:invoice.permission:delete',
  
  // Contact permissions
  canViewContacts: 'category:crm.module:core.feature:contacts.permission:view',
  canCreateContacts: 'category:crm.module:core.feature:contacts.permission:create',
  canEditContacts: 'category:crm.module:core.feature:contacts.permission:edit',
  canDeleteContacts: 'category:crm.module:core.feature:contacts.permission:delete',
  
  // Workflow permissions
  canViewWorkflows: 'category:automation.module:workflows.feature:workflows.permission:view',
  canEditWorkflows: 'category:automation.module:workflows.feature:workflows.permission:edit',
  canPublishWorkflows: 'category:automation.module:workflows.feature:workflows.permission:publish',
  
  // ... map all 50 legacy flags
};
```

### Step 3: Create Compatibility Layer

```typescript
// services/permission-compatibility.service.ts
import { Injectable } from '@nestjs/common';
import { RbacService } from '@ghl/rbac-module';
import { LEGACY_TO_NEW_PERMISSION_MAP } from '../migration/permission-mapping';

@Injectable()
export class PermissionCompatibilityService {
  constructor(private rbacService: RbacService) {}

  /**
   * Check permission using either legacy or new system
   * During migration, checks both systems
   */
  async checkPermission(
    user: User,
    legacyFlag: keyof LegacyUser,
  ): Promise<boolean> {
    // Check legacy system (still active)
    const legacyResult = user[legacyFlag] === true;

    // Check new system
    const newPermission = LEGACY_TO_NEW_PERMISSION_MAP[legacyFlag];
    const newResult = await this.rbacService.checkAccess({
      principalType: 'user',
      principalId: user.id,
      scopeChain: user.scopeChain,
      resource: newPermission,
    });

    // During parallel running, log discrepancies
    if (legacyResult !== newResult.allow) {
      console.warn('Permission mismatch detected', {
        userId: user.id,
        legacyFlag,
        legacyResult,
        newResult: newResult.allow,
      });
    }

    // Return legacy result during migration (failsafe)
    return legacyResult;
  }
}
```

---

## Phase 2: Data Migration

### Step 1: Create Default Roles

```typescript
// scripts/create-default-roles.ts
import { RbacService } from '@ghl/rbac-module';

export async function createDefaultRoles(rbacService: RbacService) {
  const defaultRoles = [
    {
      roleId: 'location-admin',
      name: 'Location Administrator',
      bindings: [
        // All permissions for location
        'category:payments.module:invoice.feature:invoice.permission:manage',
        'category:crm.module:core.feature:contacts.permission:manage',
        'category:automation.module:workflows.feature:workflows.permission:manage',
        // ... all permissions
      ],
    },
    {
      roleId: 'location-user',
      name: 'Location User',
      bindings: [
        // View-only permissions
        'category:payments.module:invoice.feature:invoice.permission:view',
        'category:crm.module:core.feature:contacts.permission:view',
      ],
    },
    {
      roleId: 'billing-specialist',
      name: 'Billing Specialist',
      bindings: [
        'category:payments.module:invoice.feature:invoice.permission:view',
        'category:payments.module:invoice.feature:invoice.permission:create',
        'category:payments.module:invoice.feature:invoice.permission:edit',
        'category:payments.module:invoice.feature:invoice.permission:send',
      ],
    },
    // ... more roles
  ];

  for (const role of defaultRoles) {
    await rbacService.createRole(role);
    console.log(`Created role: ${role.roleId}`);
  }
}
```

### Step 2: Migrate User Permissions

```typescript
// scripts/migrate-user-permissions.ts
import { RbacService } from '@ghl/rbac-module';
import { LEGACY_TO_NEW_PERMISSION_MAP } from '../migration/permission-mapping';

export async function migrateUserPermissions(
  rbacService: RbacService,
  userService: UserService,
) {
  const users = await userService.findAll();

  for (const user of users) {
    console.log(`Migrating permissions for user: ${user.id}`);

    // Collect permissions from legacy flags
    const permissions: string[] = [];
    
    for (const [legacyFlag, newPermission] of Object.entries(LEGACY_TO_NEW_PERMISSION_MAP)) {
      if (user[legacyFlag] === true) {
        permissions.push(newPermission);
      }
    }

    // Grant as direct permissions
    await rbacService.grantRole({
      principalType: 'user',
      principalId: user.id,
      scopeType: 'location',
      scopeId: user.locationId,
      directPermissions: permissions,
    });

    console.log(`Migrated ${permissions.length} permissions for user ${user.id}`);
  }

  console.log(`Migration complete: ${users.length} users migrated`);
}
```

### Step 3: Migrate to Roles (Optional, Recommended)

```typescript
// scripts/consolidate-to-roles.ts
export async function consolidateToRoles(rbacService: RbacService) {
  const users = await rbacService.listPrincipals('user');

  for (const user of users) {
    // Get user's current direct permissions
    const permissions = await rbacService.getAllPermissionsForPrincipal(
      'user',
      user.principalId,
      'location',
      user.locationId,
    );

    // Determine best matching role
    const bestRole = findBestMatchingRole(permissions.tokens);

    if (bestRole) {
      // Grant role
      await rbacService.grantRole({
        principalType: 'user',
        principalId: user.principalId,
        scopeType: 'location',
        scopeId: user.locationId,
        roleId: bestRole.roleId,
      });

      // Revoke direct permissions (now covered by role)
      await rbacService.revokeRole({
        principalType: 'user',
        principalId: user.principalId,
        scopeType: 'location',
        scopeId: user.locationId,
        directPermissions: permissions.breakdown.fromDirectAssignments,
      });

      console.log(`Consolidated user ${user.principalId} to role ${bestRole.roleId}`);
    }
  }
}

function findBestMatchingRole(permissions: string[]): Role | null {
  // Logic to match permission set to predefined roles
  // Return role with highest overlap
}
```

---

## Phase 3: Code Migration

### Step 1: Replace Permission Checks

**Before (Legacy):**

```typescript
// ❌ Legacy permission check
@Get()
async findAll(@CurrentUser() user: User) {
  if (!user.canViewInvoices) {
    throw new ForbiddenException('Cannot view invoices');
  }
  return this.invoiceService.findAll();
}
```

**After (New):**

```typescript
// ✅ New permission check with guard
@Get()
@UseGuards(RbacGuard)
@RequirePermission('category:payments.module:invoice.feature:invoice.permission:view')
async findAll() {
  return this.invoiceService.findAll();
}
```

### Step 2: Migrate Navigation

**Before (14,000 lines of hardcoded config):**

```typescript
// ❌ Legacy navigation config
export const NAVIGATION_CONFIG = {
  payments: {
    label: 'Payments',
    visible: (user) => user.canViewInvoices || user.canViewOrders,
    tabs: [
      {
        label: 'Invoices',
        visible: (user) => user.canViewInvoices,
        buttons: [
          {
            label: 'Create',
            visible: (user) => user.canCreateInvoices,
          },
        ],
      },
    ],
  },
  // ... 13,950 more lines
};
```

**After (Database-driven):**

```typescript
// ✅ New dynamic navigation
function DynamicNavigation() {
  const [navigation, setNavigation] = useState([]);

  useEffect(() => {
    // Load navigation with automatic permission filtering
    fetch('/rbac/components/navigation-authorized')
      .then((res) => res.json())
      .then((data) => setNavigation(data.navigation));
  }, []);

  return (
    <nav>
      {navigation.map((item) => (
        <NavItem key={item.componentId} item={item} />
      ))}
    </nav>
  );
}
```

### Step 3: Update Frontend Components

**Before:**

```typescript
// ❌ Legacy button rendering
function InvoiceActions({ user }: Props) {
  return (
    <div>
      {user.canCreateInvoices && (
        <button onClick={handleCreate}>Create</button>
      )}
      {user.canEditInvoices && (
        <button onClick={handleEdit}>Edit</button>
      )}
    </div>
  );
}
```

**After:**

```typescript
// ✅ New permission-controlled buttons
import { useHasPermission } from '@ghl/rbac-hooks';

function InvoiceActions() {
  const canCreate = useHasPermission('btn.invoice.invoice.create');
  const canEdit = useHasPermission('btn.invoice.invoice.edit');

  return (
    <div>
      {canCreate && <button onClick={handleCreate}>Create</button>}
      {canEdit && <button onClick={handleEdit}>Edit</button>}
    </div>
  );
}
```

---

## Phase 4: Cutover

### Step 1: Enable for Pilot Users

```typescript
// Feature flag for gradual rollout
const RBAC_ENABLED_USERS = [
  'usr_pilot_1',
  'usr_pilot_2',
  'usr_pilot_3',
];

function usePermissionSystem(userId: string): 'legacy' | 'new' {
  if (RBAC_ENABLED_USERS.includes(userId)) {
    return 'new';
  }
  return 'legacy';
}
```

### Step 2: Monitor Pilot

```typescript
// Monitoring dashboard
- Permission check latency
- Denied access attempts
- User feedback
- Error rates
- Performance metrics
```

### Step 3: Gradual Rollout

```typescript
// Week 1: 10% of users
// Week 2: 25% of users
// Week 3: 50% of users
// Week 4: 100% of users

const rolloutPercentage = getRolloutPercentage();

function shouldUseNewSystem(userId: string): boolean {
  const userHash = hashUserId(userId);
  return (userHash % 100) < rolloutPercentage;
}
```

### Step 4: Full Cutover

```typescript
// Remove compatibility layer
// Delete legacy permission checks
// Remove feature flags
// Deprecate old permission fields

// Mark legacy fields as deprecated
@Deprecated('Use RBAC system instead')
canViewInvoices: boolean;
```

---

## Rollback Plan

### Immediate Rollback (If Issues Detected)

```typescript
// 1. Disable new system via feature flag
process.env.RBAC_ENABLED = 'false';

// 2. Revert to legacy system
function checkPermission(user: User, flag: string): boolean {
  if (process.env.RBAC_ENABLED === 'false') {
    return user[flag] === true; // Use legacy
  }
  return rbacService.checkAccess(...); // Use new
}

// 3. Monitor and investigate issues
```

### Data Rollback

```typescript
// If data corruption detected
// 1. Stop migration script
// 2. Restore from backup
// 3. Re-run with fixes
```

---

## Post-Migration Cleanup

### Step 1: Remove Legacy Code

```typescript
// Delete after 2 months of stable operation
- Legacy permission fields from User model
- Legacy permission checks
- Hardcoded navigation config files
- Compatibility service
```

### Step 2: Database Cleanup

```sql
-- Remove legacy permission columns (after backup)
ALTER TABLE users DROP COLUMN canViewInvoices;
ALTER TABLE users DROP COLUMN canCreateInvoices;
-- ... all legacy columns
```

### Step 3: Documentation Update

```typescript
// Update all docs to reference new system
- Remove legacy permission references
- Update code examples
- Update API documentation
```

---

## Migration Checklist

### Pre-Migration

- [ ] Deploy RBAC system in parallel mode
- [ ] Create permission mapping
- [ ] Create default roles
- [ ] Set up monitoring and alerting
- [ ] Train team on new system

### Migration

- [ ] Run data migration script
- [ ] Verify all users migrated successfully
- [ ] Test pilot users
- [ ] Replace permission checks in code
- [ ] Migrate navigation to database
- [ ] Update frontend components

### Post-Migration

- [ ] Monitor for 2 weeks
- [ ] Collect user feedback
- [ ] Fix any issues
- [ ] Remove legacy code
- [ ] Update documentation
- [ ] Celebrate! 🎉

---

## Troubleshooting

### Issue: Permission Mismatches

**Symptom:** User had access in legacy system but not in new system.

**Solution:**
1. Check permission mapping
2. Verify role assignments
3. Check scope chain
4. Re-run migration for user

```bash
node scripts/migrate-single-user.js --userId=usr_123
```

### Issue: Performance Degradation

**Symptom:** Slower page loads after migration.

**Solution:**
1. Enable Redis caching
2. Use bulk permission checks
3. Add client-side caching
4. Optimize database indexes

### Issue: Navigation Not Showing

**Symptom:** User sees empty navigation.

**Solution:**
1. Verify components registered
2. Check permission assignments
3. Clear cache
4. Check browser console for errors

---

## Next Steps

- **Implementation:** [[Implementation Guide]] - Detailed setup instructions
- **Best Practices:** [[Best Practices]] - Optimization tips
- **API Reference:** [[API Reference]] - Complete API documentation
- **Support:** [[Troubleshooting]] - Common issues and solutions

---

## 💡 Key Takeaways

> **Zero downtime:** Parallel running ensures no service interruption during migration.

> **Gradual rollout:** Pilot users first, then gradual rollout minimizes risk.

> **Monitor closely:** Watch metrics and user feedback during rollout.

> **Keep rollback ready:** Be prepared to revert if issues arise.

---

_Last Updated: October 13, 2025_
_Maintained by: Daljeet Singh_

