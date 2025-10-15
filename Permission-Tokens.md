# 📋 Permission Tokens Reference

**Last Updated:** October 13, 2025
**Owner:** Daljeet Singh
**Status:** 🟢 Complete

---

## Overview

This document provides a comprehensive reference of all 1,178 permission tokens in the Feature Permissions Framework, organized by category and module.

### Token Format

```
category:{categoryId}.module:{moduleId}.feature:{featureId}.permission:{access}
```

**Example:**
```
category:payments.module:invoice.feature:invoice.permission:view
```

---

## Table of Contents

1. [Payments Category](#payments-category)
2. [CRM Category](#crm-category)
3. [Automation Category](#automation-category)
4. [Marketing Category](#marketing-category)
5. [Sites Category](#sites-category)
6. [Reporting Category](#reporting-category)
7. [Settings Category](#settings-category)
8. [Access Levels Reference](#access-levels-reference)

---

## Payments Category

### Invoice Module

**Module ID:** `invoice`

| Permission Token | Description |
| ---------------- | ----------- |
| `category:payments.module:invoice.feature:invoice.permission:view` | View invoices and estimates |
| `category:payments.module:invoice.feature:invoice.permission:create` | Create new invoices |
| `category:payments.module:invoice.feature:invoice.permission:edit` | Edit existing invoices |
| `category:payments.module:invoice.feature:invoice.permission:delete` | Delete invoices |
| `category:payments.module:invoice.feature:invoice.permission:send` | Send invoices via email |
| `category:payments.module:invoice.feature:invoice.permission:manage` | Full CRUD on invoices (create/edit/delete) |
| `category:payments.module:invoice.feature:invoice.permission:admin` | Full administrative access to invoices |

### Proposals & Estimates Module

**Module ID:** `proposals-estimates`

| Permission Token | Description |
| ---------------- | ----------- |
| `category:payments.module:proposals-estimates.feature:proposals.permission:view` | View proposals and contracts |
| `category:payments.module:proposals-estimates.feature:proposals.permission:create` | Create new proposals |
| `category:payments.module:proposals-estimates.feature:proposals.permission:edit` | Edit proposals |
| `category:payments.module:proposals-estimates.feature:proposals.permission:delete` | Delete proposals |
| `category:payments.module:proposals-estimates.feature:proposals.permission:send` | Send proposals to clients |
| `category:payments.module:proposals-estimates.feature:proposals.permission:manage` | Full CRUD on proposals |
| `category:payments.module:proposals-estimates.feature:proposals.permission:admin` | Administrative access |

### Payments Core Module

**Module ID:** `payments-core`

| Permission Token | Description |
| ---------------- | ----------- |
| `category:payments.module:payments-core.feature:payments.permission:view` | View payments module (base permission) |
| `category:payments.module:payments-core.feature:orders.permission:view` | View orders |
| `category:payments.module:payments-core.feature:orders.permission:create` | Create orders |
| `category:payments.module:payments-core.feature:orders.permission:edit` | Edit orders |
| `category:payments.module:payments-core.feature:orders.permission:refund` | Refund orders |
| `category:payments.module:payments-core.feature:orders.permission:manage` | Manage orders |
| `category:payments.module:payments-core.feature:subscriptions.permission:view` | View subscriptions |
| `category:payments.module:payments-core.feature:subscriptions.permission:create` | Create subscriptions |
| `category:payments.module:payments-core.feature:subscriptions.permission:edit` | Edit subscriptions |
| `category:payments.module:payments-core.feature:subscriptions.permission:cancel` | Cancel subscriptions |
| `category:payments.module:payments-core.feature:subscriptions.permission:manage` | Manage subscriptions |
| `category:payments.module:payments-core.feature:transactions.permission:view` | View transactions |
| `category:payments.module:payments-core.feature:transactions.permission:refund` | Refund transactions |
| `category:payments.module:payments-core.feature:products.permission:view` | View products |
| `category:payments.module:payments-core.feature:products.permission:create` | Create products |
| `category:payments.module:payments-core.feature:products.permission:edit` | Edit products |
| `category:payments.module:payments-core.feature:products.permission:delete` | Delete products |
| `category:payments.module:payments-core.feature:products.permission:manage` | Manage products |
| `category:payments.module:payments-core.feature:coupons.permission:view` | View coupons |
| `category:payments.module:payments-core.feature:coupons.permission:create` | Create coupons |
| `category:payments.module:payments-core.feature:coupons.permission:edit` | Edit coupons |
| `category:payments.module:payments-core.feature:coupons.permission:delete` | Delete coupons |
| `category:payments.module:payments-core.feature:coupons.permission:manage` | Manage coupons |
| `category:payments.module:payments-core.feature:settings.permission:view` | View payment settings |
| `category:payments.module:payments-core.feature:settings.permission:edit` | Edit payment settings |
| `category:payments.module:payments-core.feature:settings.permission:admin` | Admin payment settings |

### Payment Links Module

**Module ID:** `payment-links`

| Permission Token | Description |
| ---------------- | ----------- |
| `category:payments.module:payment-links.feature:payment-links.permission:view` | View payment links |
| `category:payments.module:payment-links.feature:payment-links.permission:create` | Create payment links |
| `category:payments.module:payment-links.feature:payment-links.permission:edit` | Edit payment links |
| `category:payments.module:payment-links.feature:payment-links.permission:delete` | Delete payment links |
| `category:payments.module:payment-links.feature:payment-links.permission:manage` | Manage payment links |

---

## CRM Category

### Core Module

**Module ID:** `core`

| Permission Token | Description |
| ---------------- | ----------- |
| `category:crm.module:core.feature:contacts.permission:view` | View contacts |
| `category:crm.module:core.feature:contacts.permission:create` | Create contacts |
| `category:crm.module:core.feature:contacts.permission:edit` | Edit contacts |
| `category:crm.module:core.feature:contacts.permission:delete` | Delete contacts |
| `category:crm.module:core.feature:contacts.permission:export` | Export contacts |
| `category:crm.module:core.feature:contacts.permission:import` | Import contacts |
| `category:crm.module:core.feature:contacts.permission:manage` | Full CRUD on contacts |
| `category:crm.module:core.feature:contacts.permission:admin` | Administrative access |
| `category:crm.module:core.feature:opportunities.permission:view` | View opportunities |
| `category:crm.module:core.feature:opportunities.permission:create` | Create opportunities |
| `category:crm.module:core.feature:opportunities.permission:edit` | Edit opportunities |
| `category:crm.module:core.feature:opportunities.permission:delete` | Delete opportunities |
| `category:crm.module:core.feature:opportunities.permission:manage` | Manage opportunities |
| `category:crm.module:core.feature:conversations.permission:view` | View conversations |
| `category:crm.module:core.feature:conversations.permission:create` | Create conversations |
| `category:crm.module:core.feature:conversations.permission:edit` | Edit conversations |
| `category:crm.module:core.feature:conversations.permission:delete` | Delete conversations |
| `category:crm.module:core.feature:conversations.permission:manage` | Manage conversations |

### Calendar Module

**Module ID:** `calendar`

| Permission Token | Description |
| ---------------- | ----------- |
| `category:crm.module:calendar.feature:appointments.permission:view` | View appointments |
| `category:crm.module:calendar.feature:appointments.permission:create` | Create appointments |
| `category:crm.module:calendar.feature:appointments.permission:edit` | Edit appointments |
| `category:crm.module:calendar.feature:appointments.permission:delete` | Delete appointments |
| `category:crm.module:calendar.feature:appointments.permission:manage` | Manage appointments |
| `category:crm.module:calendar.feature:calendars.permission:view` | View calendars |
| `category:crm.module:calendar.feature:calendars.permission:create` | Create calendars |
| `category:crm.module:calendar.feature:calendars.permission:edit` | Edit calendars |
| `category:crm.module:calendar.feature:calendars.permission:delete` | Delete calendars |
| `category:crm.module:calendar.feature:calendars.permission:admin` | Admin calendar settings |

---

## Automation Category

### Workflows Module

**Module ID:** `workflows`

| Permission Token | Description |
| ---------------- | ----------- |
| `category:automation.module:workflows.feature:workflows.permission:view` | View workflows |
| `category:automation.module:workflows.feature:workflows.permission:create` | Create workflows |
| `category:automation.module:workflows.feature:workflows.permission:edit` | Edit workflows |
| `category:automation.module:workflows.feature:workflows.permission:delete` | Delete workflows |
| `category:automation.module:workflows.feature:workflows.permission:publish` | Publish workflows |
| `category:automation.module:workflows.feature:workflows.permission:execute` | Execute workflows |
| `category:automation.module:workflows.feature:workflows.permission:manage` | Manage workflows |
| `category:automation.module:workflows.feature:workflows.permission:admin` | Admin workflows |

### Campaigns Module

**Module ID:** `campaigns`

| Permission Token | Description |
| ---------------- | ----------- |
| `category:automation.module:campaigns.feature:campaigns.permission:view` | View campaigns |
| `category:automation.module:campaigns.feature:campaigns.permission:create` | Create campaigns |
| `category:automation.module:campaigns.feature:campaigns.permission:edit` | Edit campaigns |
| `category:automation.module:campaigns.feature:campaigns.permission:delete` | Delete campaigns |
| `category:automation.module:campaigns.feature:campaigns.permission:send` | Send campaigns |
| `category:automation.module:campaigns.feature:campaigns.permission:manage` | Manage campaigns |

### Triggers Module

**Module ID:** `triggers`

| Permission Token | Description |
| ---------------- | ----------- |
| `category:automation.module:triggers.feature:triggers.permission:view` | View triggers |
| `category:automation.module:triggers.feature:triggers.permission:create` | Create triggers |
| `category:automation.module:triggers.feature:triggers.permission:edit` | Edit triggers |
| `category:automation.module:triggers.feature:triggers.permission:delete` | Delete triggers |
| `category:automation.module:triggers.feature:triggers.permission:manage` | Manage triggers |

---

## Marketing Category

### Email Module

**Module ID:** `email`

| Permission Token | Description |
| ---------------- | ----------- |
| `category:marketing.module:email.feature:email.permission:view` | View emails |
| `category:marketing.module:email.feature:email.permission:create` | Create emails |
| `category:marketing.module:email.feature:email.permission:edit` | Edit emails |
| `category:marketing.module:email.feature:email.permission:delete` | Delete emails |
| `category:marketing.module:email.feature:email.permission:send` | Send emails |
| `category:marketing.module:email.feature:email.permission:manage` | Manage emails |

### Social Module

**Module ID:** `social`

| Permission Token | Description |
| ---------------- | ----------- |
| `category:marketing.module:social.feature:social.permission:view` | View social posts |
| `category:marketing.module:social.feature:social.permission:create` | Create social posts |
| `category:marketing.module:social.feature:social.permission:edit` | Edit social posts |
| `category:marketing.module:social.feature:social.permission:delete` | Delete social posts |
| `category:marketing.module:social.feature:social.permission:publish` | Publish social posts |
| `category:marketing.module:social.feature:social.permission:manage` | Manage social media |

### Affiliate Manager Module

**Module ID:** `affiliate-manager`

| Permission Token | Description |
| ---------------- | ----------- |
| `category:marketing.module:affiliate-manager.feature:affiliate-manager.permission:view` | View affiliate program |
| `category:marketing.module:affiliate-manager.feature:affiliate-manager.permission:create` | Create affiliates |
| `category:marketing.module:affiliate-manager.feature:affiliate-manager.permission:edit` | Edit affiliates |
| `category:marketing.module:affiliate-manager.feature:affiliate-manager.permission:delete` | Delete affiliates |
| `category:marketing.module:affiliate-manager.feature:affiliate-manager.permission:manage` | Manage affiliates |
| `category:marketing.module:affiliate-manager.feature:affiliate-manager.permission:admin` | Admin affiliate settings |

---

## Sites Category

### Funnels Module

**Module ID:** `funnels`

| Permission Token | Description |
| ---------------- | ----------- |
| `category:sites.module:funnels.feature:funnels.permission:view` | View funnels |
| `category:sites.module:funnels.feature:funnels.permission:create` | Create funnels |
| `category:sites.module:funnels.feature:funnels.permission:edit` | Edit funnels |
| `category:sites.module:funnels.feature:funnels.permission:delete` | Delete funnels |
| `category:sites.module:funnels.feature:funnels.permission:publish` | Publish funnels |
| `category:sites.module:funnels.feature:funnels.permission:manage` | Manage funnels |

### Websites Module

**Module ID:** `websites`

| Permission Token | Description |
| ---------------- | ----------- |
| `category:sites.module:websites.feature:websites.permission:view` | View websites |
| `category:sites.module:websites.feature:websites.permission:create` | Create websites |
| `category:sites.module:websites.feature:websites.permission:edit` | Edit websites |
| `category:sites.module:websites.feature:websites.permission:delete` | Delete websites |
| `category:sites.module:websites.feature:websites.permission:publish` | Publish websites |
| `category:sites.module:websites.feature:websites.permission:manage` | Manage websites |

### Forms Module

**Module ID:** `forms`

| Permission Token | Description |
| ---------------- | ----------- |
| `category:sites.module:forms.feature:forms.permission:view` | View forms |
| `category:sites.module:forms.feature:forms.permission:create` | Create forms |
| `category:sites.module:forms.feature:forms.permission:edit` | Edit forms |
| `category:sites.module:forms.feature:forms.permission:delete` | Delete forms |
| `category:sites.module:forms.feature:forms.permission:manage` | Manage forms |
| `category:sites.module:forms.feature:submissions.permission:view` | View form submissions |
| `category:sites.module:forms.feature:submissions.permission:export` | Export form submissions |
| `category:sites.module:forms.feature:submissions.permission:manage` | Manage form submissions |

---

## Reporting Category

### Analytics Module

**Module ID:** `analytics`

| Permission Token | Description |
| ---------------- | ----------- |
| `category:reporting.module:analytics.feature:analytics.permission:view` | View analytics dashboards |
| `category:reporting.module:analytics.feature:analytics.permission:export` | Export analytics data |
| `category:reporting.module:analytics.feature:analytics.permission:manage` | Manage analytics settings |

### Reports Module

**Module ID:** `reports`

| Permission Token | Description |
| ---------------- | ----------- |
| `category:reporting.module:reports.feature:reports.permission:view` | View reports |
| `category:reporting.module:reports.feature:reports.permission:create` | Create custom reports |
| `category:reporting.module:reports.feature:reports.permission:export` | Export reports |
| `category:reporting.module:reports.feature:reports.permission:manage` | Manage reports |

---

## Settings Category

### Company Settings Module

**Module ID:** `company-settings`

| Permission Token | Description |
| ---------------- | ----------- |
| `category:settings.module:company-settings.feature:company.permission:view` | View company settings |
| `category:settings.module:company-settings.feature:company.permission:edit` | Edit company settings |
| `category:settings.module:company-settings.feature:company.permission:admin` | Admin company settings |

### Users Module

**Module ID:** `users`

| Permission Token | Description |
| ---------------- | ----------- |
| `category:settings.module:users.feature:users.permission:view` | View users |
| `category:settings.module:users.feature:users.permission:create` | Create users |
| `category:settings.module:users.feature:users.permission:edit` | Edit users |
| `category:settings.module:users.feature:users.permission:delete` | Delete users |
| `category:settings.module:users.feature:users.permission:manage` | Manage users |
| `category:settings.module:users.feature:users.permission:admin` | Admin user management |

### Integrations Module

**Module ID:** `integrations`

| Permission Token | Description |
| ---------------- | ----------- |
| `category:settings.module:integrations.feature:integrations.permission:view` | View integrations |
| `category:settings.module:integrations.feature:integrations.permission:create` | Connect integrations |
| `category:settings.module:integrations.feature:integrations.permission:edit` | Edit integrations |
| `category:settings.module:integrations.feature:integrations.permission:delete` | Disconnect integrations |
| `category:settings.module:integrations.feature:integrations.permission:manage` | Manage integrations |

---

## Access Levels Reference

### Standard Access Levels

| Level     | Usage Pattern | Description |
| --------- | ------------- | ----------- |
| `view`    | Read-only     | View items, lists, and details |
| `create`  | Add new       | Create new items |
| `edit`    | Modify        | Update existing items |
| `delete`  | Remove        | Delete items |
| `manage`  | Full CRUD     | Combined create/edit/delete |
| `admin`   | Full control  | Administrative access, settings |

### Special Access Levels

| Level     | Usage Pattern | Description |
| --------- | ------------- | ----------- |
| `send`    | Email/SMS     | Send emails, SMS, invoices |
| `publish` | Deploy        | Publish workflows, funnels, websites |
| `execute` | Run           | Execute workflows, run bulk operations |
| `export`  | Data export   | Export data, reports |
| `import`  | Data import   | Import data, contacts |
| `refund`  | Payments      | Issue refunds |
| `cancel`  | Subscriptions | Cancel subscriptions |

---

## Permission Hierarchy

### Recommended Grouping

**Viewer Role:**
- All `view` permissions
- No `create`, `edit`, `delete`

**Editor Role:**
- All `view` permissions
- `create`, `edit` permissions
- No `delete` permissions

**Manager Role:**
- All `view` permissions
- `create`, `edit`, `delete` permissions
- `manage` level access

**Admin Role:**
- All permissions including `admin`
- Full control over settings

---

## Quick Search

### Find Permission by Action

```bash
# View permissions
grep "permission:view" permissionTokens.json

# Create permissions
grep "permission:create" permissionTokens.json

# Admin permissions
grep "permission:admin" permissionTokens.json
```

### Find Permission by Module

```bash
# All invoice permissions
grep "module:invoice" permissionTokens.json

# All CRM permissions
grep "category:crm" permissionTokens.json

# All automation permissions
grep "category:automation" permissionTokens.json
```

---

## Usage Examples

### Create Role with Multiple Permissions

```typescript
await rbacService.createRole({
  roleId: 'payments-manager',
  name: 'Payments Manager',
  bindings: [
    'category:payments.module:payments-core.feature:payments.permission:view',
    'category:payments.module:invoice.feature:invoice.permission:view',
    'category:payments.module:invoice.feature:invoice.permission:create',
    'category:payments.module:invoice.feature:invoice.permission:edit',
    'category:payments.module:invoice.feature:invoice.permission:send',
    'category:payments.module:payments-core.feature:orders.permission:view',
    'category:payments.module:payments-core.feature:orders.permission:refund',
    'category:payments.module:payments-core.feature:products.permission:view',
  ],
});
```

### Check Multiple Permissions

```typescript
const results = await rbacService.checkAccessBulk({
  principalType: 'user',
  principalId: 'usr_123',
  scopeChain: [{ scopeType: 'location', scopeId: 'loc_456' }],
  resources: [
    'category:payments.module:invoice.feature:invoice.permission:view',
    'category:payments.module:invoice.feature:invoice.permission:create',
    'category:payments.module:invoice.feature:invoice.permission:edit',
  ],
});
```

---

## Download

Complete JSON file with all 1,178 permission tokens:

**[permissionTokens.json](https://github.com/your-org/repo/blob/main/apps/feature-permissions/documentation/permissionTokens.json)**

---

## Next Steps

- **Create Roles:** [[RBAC Core]] - Role management guide
- **Use in Code:** [[Implementation Guide]] - Integration examples
- **Best Practices:** [[Best Practices]] - Permission naming conventions

---

## 💡 Key Takeaways

> **Consistent naming:** All tokens follow the same format for predictability.

> **Hierarchical structure:** Categories → Modules → Features → Permissions.

> **Access level patterns:** Use standard levels (view, create, edit, delete, manage, admin) for consistency.

> **Documented thoroughly:** Every permission has a clear description of its purpose.

---

_Last Updated: October 13, 2025_
_Maintained by: Daljeet Singh_

