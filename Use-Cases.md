# 💼 Use Cases

**Last Updated:** October 13, 2025
**Owner:** Daljeet Singh
**Status:** 🟢 Complete

---

## Overview

This document provides real-world use cases and implementation examples for the Feature Permissions Framework, demonstrating how to solve common authorization scenarios.

---

## Table of Contents

1. [Multi-Location Agency Setup](#multi-location-agency-setup)
2. [Custom Role for Billing Department](#custom-role-for-billing-department)
3. [White-Label Partner Permissions](#white-label-partner-permissions)
4. [Temporary Contractor Access](#temporary-contractor-access)
5. [API Integration with Service Account](#api-integration-with-service-account)
6. [Dynamic Navigation Based on Plan](#dynamic-navigation-based-on-plan)
7. [Granular Button Permissions](#granular-button-permissions)
8. [Audit Trail and Compliance](#audit-trail-and-compliance)

---

## Multi-Location Agency Setup

### Scenario

An agency "ACME Marketing" has 3 locations:
- **Dallas Office** - Full-service team
- **Austin Office** - Sales team only
- **Houston Office** - Support team only

Each location needs different permission sets.

### Implementation

```typescript
// 1. Define roles
const roles = [
  {
    roleId: 'full-service-manager',
    name: 'Full Service Manager',
    bindings: [
      'category:payments.module:invoice.feature:invoice.permission:view',
      'category:payments.module:invoice.feature:invoice.permission:create',
      'category:payments.module:invoice.feature:invoice.permission:edit',
      'category:crm.module:core.feature:contacts.permission:view',
      'category:crm.module:core.feature:contacts.permission:create',
      'category:crm.module:core.feature:opportunities.permission:manage',
      'category:automation.module:workflows.feature:workflows.permission:view',
    ],
  },
  {
    roleId: 'sales-representative',
    name: 'Sales Representative',
    bindings: [
      'category:crm.module:core.feature:contacts.permission:view',
      'category:crm.module:core.feature:contacts.permission:create',
      'category:crm.module:core.feature:opportunities.permission:view',
      'category:crm.module:core.feature:opportunities.permission:create',
    ],
  },
  {
    roleId: 'support-specialist',
    name: 'Support Specialist',
    bindings: [
      'category:crm.module:core.feature:contacts.permission:view',
      'category:crm.module:core.feature:conversations.permission:view',
      'category:crm.module:core.feature:conversations.permission:create',
    ],
  },
];

for (const role of roles) {
  await rbacService.createRole(role);
}

// 2. Assign roles to users by location
// Dallas Office - Full service team
await rbacService.grantRole({
  principalType: 'user',
  principalId: 'usr_john_dallas',
  scopeType: 'location',
  scopeId: 'loc_dallas_123',
  roleId: 'full-service-manager',
});

// Austin Office - Sales team
await rbacService.grantRole({
  principalType: 'user',
  principalId: 'usr_jane_austin',
  scopeType: 'location',
  scopeId: 'loc_austin_456',
  roleId: 'sales-representative',
});

// Houston Office - Support team
await rbacService.grantRole({
  principalType: 'user',
  principalId: 'usr_bob_houston',
  scopeType: 'location',
  scopeId: 'loc_houston_789',
  roleId: 'support-specialist',
});

// 3. Company-wide admin (can access all locations)
await rbacService.grantRole({
  principalType: 'user',
  principalId: 'usr_ceo_acme',
  scopeType: 'company',
  scopeId: 'comp_acme_001',
  roleId: 'full-service-manager',
});
```

### Result

- Dallas users: Full access to invoices, CRM, and workflows
- Austin users: CRM and opportunities only
- Houston users: Contact viewing and conversations only
- CEO: Access to all 3 locations with full permissions

---

## Custom Role for Billing Department

### Scenario

The billing department needs:
- ✅ Full access to invoices, orders, and transactions
- ✅ View-only access to contacts and products
- ❌ No access to workflows or marketing

### Implementation

```typescript
// 1. Create custom tenant role
await rbacService.createTenantRole({
  roleId: 'acme-billing-specialist',
  name: 'ACME Billing Specialist',
  description: 'Custom role for billing department',
  ownerType: 'company',
  ownerId: 'comp_acme_001',
  bindings: [
    // Full invoice access
    'category:payments.module:invoice.feature:invoice.permission:view',
    'category:payments.module:invoice.feature:invoice.permission:create',
    'category:payments.module:invoice.feature:invoice.permission:edit',
    'category:payments.module:invoice.feature:invoice.permission:send',
    
    // Full orders access
    'category:payments.module:payments-core.feature:orders.permission:view',
    'category:payments.module:payments-core.feature:orders.permission:edit',
    'category:payments.module:payments-core.feature:orders.permission:refund',
    
    // Full transactions access
    'category:payments.module:payments-core.feature:transactions.permission:view',
    'category:payments.module:payments-core.feature:transactions.permission:refund',
    
    // View-only access to contacts (for billing info)
    'category:crm.module:core.feature:contacts.permission:view',
    
    // View-only access to products (for invoice line items)
    'category:payments.module:payments-core.feature:products.permission:view',
  ],
});

// 2. Assign to billing team
const billingTeam = ['usr_alice_billing', 'usr_charlie_billing', 'usr_david_billing'];

for (const userId of billingTeam) {
  await rbacService.grantRole({
    principalType: 'user',
    principalId: userId,
    scopeType: 'company',
    scopeId: 'comp_acme_001',
    roleId: 'acme-billing-specialist',
  });
}
```

### Result

Billing team can:
- ✅ Manage invoices, orders, and transactions
- ✅ View contacts and products
- ❌ Cannot access workflows, marketing, or other modules

---

## White-Label Partner Permissions

### Scenario

White-label partner "Partner XYZ" needs:
- Access to their own organization
- Cannot see other partners' data
- Custom branding and navigation

### Implementation

```typescript
// 1. Create organization-scoped role
await rbacService.createTenantRole({
  roleId: 'partner-xyz-admin',
  name: 'Partner XYZ Admin',
  ownerType: 'organization',
  ownerId: 'org_partner_xyz',
  bindings: [
    // Full access to their companies
    'category:settings.module:company-settings.feature:company.permission:view',
    'category:settings.module:company-settings.feature:company.permission:edit',
    
    // User management
    'category:settings.module:users.feature:users.permission:view',
    'category:settings.module:users.feature:users.permission:create',
    'category:settings.module:users.feature:users.permission:edit',
    
    // CRM access
    'category:crm.module:core.feature:contacts.permission:manage',
    'category:crm.module:core.feature:opportunities.permission:manage',
    
    // Payments access
    'category:payments.module:invoice.feature:invoice.permission:manage',
  ],
});

// 2. Assign to partner admin
await rbacService.grantRole({
  principalType: 'user',
  principalId: 'usr_partner_xyz_admin',
  scopeType: 'organization',
  scopeId: 'org_partner_xyz',
  roleId: 'partner-xyz-admin',
});

// 3. Custom navigation for partner
const partnerNavigation = [
  {
    componentId: 'nav.partner-dashboard',
    componentType: 'nav',
    moduleId: 'dashboard',
    permissions: {
      all: ['category:settings.module:company-settings.feature:company.permission:view'],
    },
    meta: {
      label: 'Partner Dashboard',
      icon: 'dashboard',
      route: '/partner/dashboard',
      order: 1,
    },
    isActive: true,
  },
  // ... other partner-specific nav items
];

for (const nav of partnerNavigation) {
  await rbacService.upsertComponentPermission(nav);
}
```

### Result

- Partner sees only their organization's data
- Custom navigation tailored to their needs
- Complete isolation from other partners

---

## Temporary Contractor Access

### Scenario

Need to grant temporary access to a contractor for 30 days to:
- View invoices
- Create proposals
- Cannot delete anything

### Implementation

```typescript
// 1. Grant direct permissions (no role assignment)
await rbacService.grantRole({
  principalType: 'user',
  principalId: 'usr_contractor_temp',
  scopeType: 'location',
  scopeId: 'loc_dallas_123',
  directPermissions: [
    'category:payments.module:invoice.feature:invoice.permission:view',
    'category:payments.module:proposals-estimates.feature:proposals.permission:view',
    'category:payments.module:proposals-estimates.feature:proposals.permission:create',
  ],
});

// 2. Schedule automatic revocation (using job scheduler)
const expiryDate = new Date();
expiryDate.setDate(expiryDate.getDate() + 30);

await scheduleJob({
  jobType: 'revoke-permissions',
  executionTime: expiryDate,
  payload: {
    principalType: 'user',
    principalId: 'usr_contractor_temp',
    scopeType: 'location',
    scopeId: 'loc_dallas_123',
  },
});

// 3. Monitor activity
logger.info('Temporary access granted', {
  userId: 'usr_contractor_temp',
  expiryDate,
  permissions: ['invoice:view', 'proposals:create'],
});
```

### Result

- Contractor gets limited, temporary access
- Automatically revoked after 30 days
- No role membership, just direct permissions

---

## API Integration with Service Account

### Scenario

External system needs to:
- Create contacts via API
- Create invoices
- Cannot access sensitive data

### Implementation

```typescript
// 1. Register service account
await rbacService.registerPrincipal({
  principalType: 'serviceAccount',
  principalId: 'svc_external_crm_sync',
  displayName: 'External CRM Sync Service',
  external: true,
});

// 2. Create API-specific role
await rbacService.createRole({
  roleId: 'api-crm-sync',
  name: 'API CRM Sync',
  bindings: [
    'category:crm.module:core.feature:contacts.permission:view',
    'category:crm.module:core.feature:contacts.permission:create',
    'category:crm.module:core.feature:contacts.permission:edit',
    'category:payments.module:invoice.feature:invoice.permission:view',
    'category:payments.module:invoice.feature:invoice.permission:create',
  ],
});

// 3. Grant role to service account
await rbacService.grantRole({
  principalType: 'serviceAccount',
  principalId: 'svc_external_crm_sync',
  scopeType: 'company',
  scopeId: 'comp_acme_001',
  roleId: 'api-crm-sync',
});

// 4. Generate long-lived API token
const token = await rbacAuthService.generateTokens({
  principalType: 'serviceAccount',
  principalId: 'svc_external_crm_sync',
  scopeChain: [
    { scopeType: 'company', scopeId: 'comp_acme_001' },
    { scopeType: 'global' },
  ],
  customExpiry: '365d', // 1 year
});

// 5. Return API key to customer
return {
  apiKey: token.accessToken,
  expiresAt: new Date(Date.now() + 365 * 24 * 60 * 60 * 1000),
  permissions: ['contacts:view', 'contacts:create', 'contacts:edit', 'invoice:view', 'invoice:create'],
};
```

### Result

- External system can authenticate via API key
- Limited to contact and invoice operations
- Audit trail shows all actions by service account

---

## Dynamic Navigation Based on Plan

### Scenario

Different subscription plans show different features:
- **Basic Plan:** Contacts, Calendar only
- **Pro Plan:** + Invoices, Workflows
- **Enterprise Plan:** + Advanced reporting, integrations

### Implementation

```typescript
// 1. Define plan-specific permissions
const planPermissions = {
  basic: [
    'category:crm.module:core.feature:contacts.permission:view',
    'category:crm.module:core.feature:contacts.permission:create',
    'category:crm.module:calendar.feature:appointments.permission:view',
    'category:crm.module:calendar.feature:appointments.permission:create',
  ],
  pro: [
    ...planPermissions.basic,
    'category:payments.module:invoice.feature:invoice.permission:view',
    'category:payments.module:invoice.feature:invoice.permission:create',
    'category:automation.module:workflows.feature:workflows.permission:view',
    'category:automation.module:workflows.feature:workflows.permission:create',
  ],
  enterprise: [
    ...planPermissions.pro,
    'category:reporting.module:analytics.feature:analytics.permission:view',
    'category:reporting.module:reports.feature:reports.permission:view',
    'category:settings.module:integrations.feature:integrations.permission:manage',
  ],
};

// 2. Create plan-specific roles
for (const [plan, permissions] of Object.entries(planPermissions)) {
  await rbacService.createRole({
    roleId: `plan-${plan}-user`,
    name: `${plan.charAt(0).toUpperCase() + plan.slice(1)} Plan User`,
    bindings: permissions,
  });
}

// 3. Assign role based on subscription
async function assignPlanPermissions(userId: string, locationId: string, plan: string) {
  const roleId = `plan-${plan}-user`;
  
  await rbacService.grantRole({
    principalType: 'user',
    principalId: userId,
    scopeType: 'location',
    scopeId: locationId,
    roleId,
  });
}

// 4. On plan upgrade, swap roles
async function upgradePlan(userId: string, locationId: string, fromPlan: string, toPlan: string) {
  // Revoke old plan role
  await rbacService.revokeRole({
    principalType: 'user',
    principalId: userId,
    scopeType: 'location',
    scopeId: locationId,
    roleId: `plan-${fromPlan}-user`,
  });

  // Grant new plan role
  await rbacService.grantRole({
    principalType: 'user',
    principalId: userId,
    scopeType: 'location',
    scopeId: locationId,
    roleId: `plan-${toPlan}-user`,
  });

  // Clear permission cache
  await cacheService.clearPrincipalCache(userId);
}
```

### Result

- Navigation automatically shows/hides based on subscription plan
- Upgrade instantly unlocks new features
- No hardcoded plan checks in UI code

---

## Granular Button Permissions

### Scenario

On the invoice detail page:
- "Edit" button: Requires edit OR manage permission
- "Delete" button: Requires delete OR admin permission
- "Send" button: Requires send permission
- "Refund" button: Requires admin permission only

### Implementation

```typescript
// 1. Register button components
const buttons = [
  {
    componentId: 'btn.invoice.invoice.edit',
    componentType: 'button',
    moduleId: 'invoice',
    permissions: {
      any: [
        'category:payments.module:invoice.feature:invoice.permission:edit',
        'category:payments.module:invoice.feature:invoice.permission:manage',
      ],
    },
    meta: { label: 'Edit', action: 'edit' },
  },
  {
    componentId: 'btn.invoice.invoice.delete',
    componentType: 'button',
    moduleId: 'invoice',
    permissions: {
      any: [
        'category:payments.module:invoice.feature:invoice.permission:delete',
        'category:payments.module:invoice.feature:invoice.permission:admin',
      ],
    },
    meta: { label: 'Delete', action: 'delete' },
  },
  {
    componentId: 'btn.invoice.invoice.send',
    componentType: 'button',
    moduleId: 'invoice',
    permissions: {
      any: ['category:payments.module:invoice.feature:invoice.permission:send'],
    },
    meta: { label: 'Send', action: 'send' },
  },
  {
    componentId: 'btn.invoice.invoice.refund',
    componentType: 'button',
    moduleId: 'invoice',
    permissions: {
      all: ['category:payments.module:invoice.feature:invoice.permission:admin'],
    },
    meta: { label: 'Refund', action: 'refund' },
  },
];

for (const btn of buttons) {
  await rbacService.upsertComponentPermission(btn);
}

// 2. Frontend: Bulk check on page load
function InvoiceDetailPage() {
  const [permissions, setPermissions] = useState({});

  useEffect(() => {
    async function loadPermissions() {
      const results = await checkBulkAccess([
        'btn.invoice.invoice.edit',
        'btn.invoice.invoice.delete',
        'btn.invoice.invoice.send',
        'btn.invoice.invoice.refund',
      ]);
      setPermissions(results);
    }
    loadPermissions();
  }, []);

  return (
    <div>
      <h1>Invoice Detail</h1>
      
      <div className="actions">
        {permissions['btn.invoice.invoice.edit']?.allow && (
          <button onClick={handleEdit}>Edit</button>
        )}
        {permissions['btn.invoice.invoice.delete']?.allow && (
          <button onClick={handleDelete}>Delete</button>
        )}
        {permissions['btn.invoice.invoice.send']?.allow && (
          <button onClick={handleSend}>Send</button>
        )}
        {permissions['btn.invoice.invoice.refund']?.allow && (
          <button onClick={handleRefund}>Refund</button>
        )}
      </div>
    </div>
  );
}
```

### Result

- Buttons automatically show/hide based on user permissions
- "Any" logic allows multiple permission paths
- Single bulk permission check optimizes performance

---

## Audit Trail and Compliance

### Scenario

Track all permission changes for compliance:
- Who granted/revoked permissions
- When changes occurred
- What permissions were affected

### Implementation

```typescript
// 1. Audit logging service
@Injectable()
export class AuditService {
  async logPermissionChange(event: {
    action: 'grant' | 'revoke';
    principalId: string;
    scopeId: string;
    roleId?: string;
    permissions?: string[];
    performedBy: string;
    timestamp: Date;
  }) {
    await this.firestore.collection('audit_logs').add({
      ...event,
      eventType: 'permission_change',
    });
  }
}

// 2. Wrap RBAC operations with audit logging
async function grantRoleWithAudit(params: {
  principalId: string;
  scopeId: string;
  roleId: string;
  performedBy: string;
}) {
  // Grant role
  await rbacService.grantRole({
    principalType: 'user',
    principalId: params.principalId,
    scopeType: 'location',
    scopeId: params.scopeId,
    roleId: params.roleId,
  });

  // Log audit event
  await auditService.logPermissionChange({
    action: 'grant',
    principalId: params.principalId,
    scopeId: params.scopeId,
    roleId: params.roleId,
    performedBy: params.performedBy,
    timestamp: new Date(),
  });

  // Send notification
  await notificationService.send({
    to: params.principalId,
    subject: 'Permissions Updated',
    body: `You have been granted the role: ${params.roleId}`,
  });
}

// 3. Query audit logs
async function getAuditTrail(principalId: string, startDate: Date, endDate: Date) {
  return await firestore
    .collection('audit_logs')
    .where('principalId', '==', principalId)
    .where('timestamp', '>=', startDate)
    .where('timestamp', '<=', endDate)
    .orderBy('timestamp', 'desc')
    .get();
}
```

### Result

- Complete audit trail of all permission changes
- Compliance reporting
- User notifications on permission changes

---

## Next Steps

- **Implementation:** [[Implementation Guide]] - Step-by-step setup
- **API Reference:** [[API Reference]] - Complete endpoint documentation
- **Best Practices:** [[Best Practices]] - Patterns and recommendations

---

## 💡 Key Takeaways

> **Scope hierarchy enables flexibility:** Use location/company/org scopes for multi-tenant scenarios.

> **Custom roles per tenant:** Create tenant-specific roles for unique requirements.

> **Bulk permission checks:** Always use bulk checks for UI hydration to minimize API calls.

> **Audit everything:** Track permission changes for compliance and troubleshooting.

---

_Last Updated: October 13, 2025_
_Maintained by: Daljeet Singh_

