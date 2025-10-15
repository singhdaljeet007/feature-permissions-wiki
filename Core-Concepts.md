# 📘 2. Core Concepts

**Last Updated:** October 10, 2025
**Owner:** Daljeet Singh
**Status:** 🟢 Complete

---

## 2.1 Permission Token Structure

### 🆕 Hierarchical Token Formats

The system now supports **three levels** of permission tokens for maximum efficiency:

#### Level 1: Category-Level (Broadest) 🆕
```
Format: category:{categoryId}.permission:{access}
Example: category:payments.permission:admin

Grants: All modules and features in the category
Reduction: 96% fewer tokens! (26 → 1)
```

#### Level 2: Module-Level (Targeted) 🆕
```
Format: category:{categoryId}.module:{moduleId}.permission:{access}
Example: category:payments.module:invoice.permission:admin

Grants: All features within the module
```

#### Level 3: Feature-Level (Granular) - Original Format
```
Format: category:{categoryId}.module:{moduleId}.feature:{featureId}.permission:{access}
Example: category:payments.module:payments-core.feature:orders.permission:view

Grants: Specific feature only
```

### Legacy Token Format (Still Supported)

```
category:{categoryId}.module:{moduleId}.feature:{featureId}.permission:{access}
```

### Components Explained

| Component    | Description                                               | Example    |
| ------------ | --------------------------------------------------------- | ---------- |
| **category** | Top-level grouping (payments, crm, automation, marketing) | `payments` |
| **module**   | Specific module within category                           | `invoice`  |
| **feature**  | Specific feature within module                            | `invoice`  |
| **access**   | Access level (view, create, edit, delete, manage, admin)  | `view`     |

### Access Levels

| Level     | Description                     | Typical Use                         |
| --------- | ------------------------------- | ----------------------------------- |
| `view`    | Read-only access                | View invoices, contacts, reports    |
| `create`  | Can create new items            | Create new invoice, add contact     |
| `edit`    | Can modify existing items       | Update invoice details              |
| `delete`  | Can remove items                | Delete invoice, remove contact      |
| `manage`  | Combined create/edit/delete     | Full CRUD operations                |
| `admin`   | Full administrative access      | Configure settings, manage users    |
| `publish` | Special: publish/deploy actions | Publish workflow, deploy automation |
| `execute` | Special: execute operations     | Run bulk operations, export data    |

### Examples by Category

#### Payments Category

```typescript
// Invoice permissions
'category:payments.module:invoice.feature:invoice.permission:view'
'category:payments.module:invoice.feature:invoice.permission:create'
'category:payments.module:invoice.feature:invoice.permission:edit'
'category:payments.module:invoice.feature:invoice.permission:delete'
'category:payments.module:invoice.feature:invoice.permission:admin'

// Orders permissions
'category:payments.module:payments-core.feature:orders.permission:view'
'category:payments.module:payments-core.feature:orders.permission:manage'

// Subscriptions permissions
'category:payments.module:payments-core.feature:subscriptions.permission:view'
'category:payments.module:payments-core.feature:subscriptions.permission:manage'

// Products permissions
'category:payments.module:payments-core.feature:products.permission:view'
'category:payments.module:payments-core.feature:products.permission:edit'

// Payment Links permissions
'category:payments.module:payment-links.feature:payment-links.permission:view'
'category:payments.module:payment-links.feature:payment-links.permission:create'
```

#### CRM Category

```typescript
// Contacts permissions
'category:crm.module:core.feature:contacts.permission:view'
'category:crm.module:core.feature:contacts.permission:create'
'category:crm.module:core.feature:contacts.permission:edit'
'category:crm.module:core.feature:contacts.permission:delete'

// Opportunities permissions
'category:crm.module:core.feature:opportunities.permission:view'
'category:crm.module:core.feature:opportunities.permission:manage'

// Conversations permissions
'category:crm.module:core.feature:conversations.permission:view'
'category:crm.module:core.feature:conversations.permission:edit'
```

#### Automation Category

```typescript
// Workflows permissions
'category:automation.module:workflows.feature:workflows.permission:view'
'category:automation.module:workflows.feature:workflows.permission:create'
'category:automation.module:workflows.feature:workflows.permission:edit'
'category:automation.module:workflows.feature:workflows.permission:publish'

// Campaigns permissions
'category:automation.module:campaigns.feature:campaigns.permission:view'
'category:automation.module:campaigns.feature:campaigns.permission:manage'

// Triggers permissions
'category:automation.module:triggers.feature:triggers.permission:view'
'category:automation.module:triggers.feature:triggers.permission:edit'
```

#### Marketing Category

```typescript
// Email permissions
'category:marketing.module:email.feature:email.permission:view'
'category:marketing.module:email.feature:email.permission:create'
'category:marketing.module:email.feature:email.permission:send'

// Social permissions
'category:marketing.module:social.feature:social.permission:view'
'category:marketing.module:social.feature:social.permission:publish'

// Affiliate Manager permissions
'category:marketing.module:affiliate-manager.feature:affiliate-manager.permission:view'
'category:marketing.module:affiliate-manager.feature:affiliate-manager.permission:admin'
```

---

## 2.2 UI Component IDs

### Format Specification

UI components follow this standardized format:

```
{type}.{module}.{feature}[.{action}]
```

### Component Types

#### Navigation Components

**Format:** `nav.{module}.{feature}`

Used for top-level navigation items in sidebar.

**Examples:**

```typescript
'nav.payments-core.payments' // Main Payments navigation
'nav.core.contacts' // Contacts navigation
'nav.workflows.workflows' // Workflows navigation
'nav.calendar.appointments' // Calendar navigation
'nav.marketing.emails' // Email marketing navigation
```

#### Tab Components

**Format:** `tab.{module}.{feature}`

Used for sub-navigation tabs under a main navigation item.

**Examples:**

```typescript
'tab.invoice.invoice' // Invoices & Estimates tab
'tab.proposals-estimates.proposals' // Documents & Contracts tab
'tab.payments-core.orders' // Orders tab
'tab.payments-core.subscriptions' // Subscriptions tab
'tab.payment-links.payment-links' // Payment Links tab
'tab.payments-core.transactions' // Transactions tab
'tab.payments-core.products' // Products tab
'tab.payments-core.coupons' // Coupons tab
'tab.payments-core.settings' // Settings tab
```

#### Page Components

**Format:** `page.{module}.{feature}[.{page-type}]`

Used for identifying specific pages within a feature.

**Examples:**

```typescript
'page.invoice.invoice.list' // Invoice list page
'page.invoice.invoice.detail' // Invoice detail page
'page.core.contacts.list' // Contacts list page
'page.core.contacts.detail' // Contact detail page
'page.workflows.flows.builder' // Workflow builder page
```

#### Button Components

**Format:** `btn.{module}.{feature}.{action}`

Used for permission-controlled buttons within pages.

**Examples:**

```typescript
'btn.invoice.invoice.create' // Create Invoice button
'btn.invoice.invoice.edit' // Edit Invoice button
'btn.invoice.invoice.delete' // Delete Invoice button
'btn.invoice.invoice.send' // Send Invoice button
'btn.core.contacts.delete' // Delete Contact button
'btn.workflows.flows.publish' // Publish Workflow button
'btn.payments-core.orders.refund' // Refund Order button
```

#### Form Components

**Format:** `form.{module}.{feature}.{name}`

Used for permission-controlled forms.

**Examples:**

```typescript
'form.invoice.invoice.create' // Create Invoice form
'form.invoice.invoice.edit' // Edit Invoice form
'form.core.contacts.edit' // Edit Contact form
'form.workflows.flows.builder' // Workflow Builder form
'form.payments-core.products.add' // Add Product form
```

### Component ID → Permission Mapping

When checking permissions for a component, the mapping is:

```typescript
Component ID: 'nav.payments-core.payments'
  ↓
Permission: 'category:payments.module:payments-core.feature:payments.permission:view'

Component ID: 'tab.invoice.invoice'
  ↓
Permission: 'category:payments.module:invoice.feature:invoice.permission:view'

Component ID: 'btn.invoice.invoice.create'
  ↓
Permission: 'category:payments.module:invoice.feature:invoice.permission:create'
```

---

## 2.3 Roles & Bindings

### Role Structure

```typescript
{
  roleId: string;           // Unique identifier (e.g., "invoice-manager")
  name: string;             // Display name (e.g., "Invoice Manager")
  description?: string;     // Optional description
  bindings: string[];       // Array of permission tokens
  isSystemRole: boolean;    // True for system roles, false for tenant roles
  metadata?: object;        // Optional custom metadata
  createdAt: Date;
  updatedAt: Date;
}
```

### System Roles vs Tenant Roles

| Type             | Scope      | Created By      | Use Case                                           |
| ---------------- | ---------- | --------------- | -------------------------------------------------- |
| **System Roles** | Global     | Platform admins | Standard roles like "Admin", "Manager", "Viewer"   |
| **Tenant Roles** | Per-tenant | Tenant admins   | Custom roles like "Regional Manager", "Sales Lead" |

### Role Examples

#### Example 1: Invoice Manager

```typescript
{
  "roleId": "invoice-manager",
  "name": "Invoice Manager",
  "description": "Can view, create, and edit invoices",
  "isSystemRole": true,
  "bindings": [
    "category:payments.module:invoice.feature:invoice.permission:view",
    "category:payments.module:invoice.feature:invoice.permission:create",
    "category:payments.module:invoice.feature:invoice.permission:edit",
    "category:payments.module:products.feature:products.permission:view"
  ]
}
```

#### Example 2: Sales Representative

```typescript
{
  "roleId": "sales-rep",
  "name": "Sales Representative",
  "description": "Access to CRM and opportunities",
  "isSystemRole": true,
  "bindings": [
    "category:crm.module:core.feature:contacts.permission:view",
    "category:crm.module:core.feature:contacts.permission:create",
    "category:crm.module:core.feature:contacts.permission:edit",
    "category:crm.module:core.feature:opportunities.permission:view",
    "category:crm.module:core.feature:opportunities.permission:manage",
    "category:crm.module:core.feature:conversations.permission:view"
  ]
}
```

#### Example 3: Marketing Specialist

```typescript
{
  "roleId": "marketing-specialist",
  "name": "Marketing Specialist",
  "description": "Email and social marketing access",
  "isSystemRole": true,
  "bindings": [
    "category:marketing.module:email.feature:email.permission:view",
    "category:marketing.module:email.feature:email.permission:create",
    "category:marketing.module:email.feature:email.permission:send",
    "category:marketing.module:social.feature:social.permission:view",
    "category:marketing.module:social.feature:social.permission:publish",
    "category:automation.module:campaigns.feature:campaigns.permission:view"
  ]
}
```

### Permission Bindings

Bindings are the permission tokens assigned to a role. They determine what actions users with that role can perform.

**Best Practices:**

- ✅ Group related permissions together
- ✅ Follow principle of least privilege
- ✅ Use wildcards sparingly
- ✅ Document why each permission is needed

---

## 2.4 Scope Chain

### Hierarchical Scopes

The framework supports 4 levels of scope:

```
Global (Platform-wide)
  └── Organization (Multi-company entity)
      └── Company (Agency/Business)
          └── Location (Sub-account/Branch)
```

### Scope Types

| Scope            | Description                    | Example Use             |
| ---------------- | ------------------------------ | ----------------------- |
| **Global**       | Platform-wide permissions      | Platform administrators |
| **Organization** | Organization-level permissions | White-label partners    |
| **Company**      | Company-level permissions      | Agency administrators   |
| **Location**     | Location-level permissions     | Sub-account users       |

### Scope Chain Format

```typescript
;[
  { scopeType: 'location', scopeId: 'loc_123' },
  { scopeType: 'company', scopeId: 'comp_456' },
  { scopeType: 'organization', scopeId: 'org_789' },
  { scopeType: 'global' },
]
```

### Permission Resolution

Permissions are resolved from **most specific → least specific**:

1. Check **Location** scope
2. If not found, check **Company** scope
3. If not found, check **Organization** scope
4. If not found, check **Global** scope

**Example:**

```
User requests: View Contacts
Scope Chain: location → company → global

Step 1: Check location_loc_123 for "contacts.view" → Not Found
Step 2: Check company_comp_456 for "contacts.view" → Found! ✅
Result: Permission Granted
```

### Scope Isolation

Permissions granted at one scope do NOT automatically apply to other scopes:

```
❌ Location permissions ≠ Company permissions
✅ Each scope is isolated
✅ Must explicitly grant at each level if needed
```

---

## 2.5 Principals

### Principal Types

| Type                | Description       | Use Case                    |
| ------------------- | ----------------- | --------------------------- |
| **User**            | Human users       | Regular users, admins       |
| **API Key**         | Service accounts  | Integrations, automations   |
| **Service Account** | Internal services | Microservices communication |

### Principal Format

```typescript
{
  principalType: 'user' | 'apiKey' | 'serviceAccount',
  principalId: string  // Unique identifier
}
```

### Examples

#### User Principal

```typescript
{
  "principalType": "user",
  "principalId": "usr_abc123"
}
```

#### API Key Principal

```typescript
{
  "principalType": "apiKey",
  "principalId": "sk_live_xyz789"
}
```

#### Service Account Principal

```typescript
{
  "principalType": "serviceAccount",
  "principalId": "svc_billing_processor"
}
```

---

## Quick Reference Card

### Permission Token

```
category:payments.module:invoice.feature:invoice.permission:create
└──────┘ └──────┘       └──────┘        └──────┘         └──────┘
  Cat     Module         Feature        Feature-ID        Access
```

### Component ID

```
btn.invoice.invoice.create
└─┘ └──────┘ └──────┘ └────┘
Type Module  Feature  Action
```

### Role Assignment

```
Principal + Scope + Role = Effective Permissions
```

---

## Next Steps

- **Continue:** [3. JWT Authentication](#) - Learn about token system
- **Jump to:** [4. RBAC Core System](#) - API endpoints and usage
- **Reference:** [10. Permission Token Reference](#) - Complete permission list

---

## 💡 Key Takeaways

> **Remember:** Permission tokens define WHAT, component IDs define WHERE in the UI.

> **Tip:** Start with predefined system roles, create custom tenant roles as needed.

> **Note:** Scope chain allows flexible multi-tenant permission management.
