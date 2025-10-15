# 📘 10. Components API Reference

**Last Updated:** October 14, 2025
**Owner:** Daljeet Singh
**Status:** 🟢 Complete

---

## 10.1 Overview

The Components API enables registration of UI components (buttons, navigation, pages, etc.) with permission-based visibility control. This creates a **permission-controlled UI** where users only see components they have access to.

### Base URL

```
https://dev.leadconnectorhq.com/components
```

### Key Concepts

- **Component**: Any UI element (button, nav item, page, tab, form, etc.)
- **Component Type**: Predefined types (navigation, button, page, tab, etc.)
- **Permission Expression**: Flexible AND/OR logic for access control
- **Metadata**: Additional component data (label, icon, route, etc.)

---

## 10.2 Component Types

| Type         | ID Format                            | Use Case                  |
| ------------ | ------------------------------------ | ------------------------- |
| `navigation` | `nav.{module}.{feature}`             | Menu items, sidebar links |
| `page`       | `page.{module}.{feature}`            | Full pages/routes         |
| `tab`        | `tab.{module}.{feature}.{tabName}`   | Tab sections              |
| `button`     | `btn.{module}.{feature}.{action}`    | Action buttons            |
| `form`       | `form.{module}.{feature}.{formName}` | Forms                     |
| `field`      | `field.{module}.{feature}.{name}`    | Individual fields         |
| `widget`     | `widget.{module}.{feature}`          | Dashboard widgets         |
| `section`    | `section.{module}.{feature}`         | Page sections             |

### Component ID Examples

```
nav.payments.invoices
page.payments.invoices.list
tab.crm.contacts.details
btn.payments.invoices.create
form.crm.contacts.edit
field.crm.contacts.email
widget.dashboard.revenue
```

---

## 10.3 Register Component

### POST /components/register

Register or update a UI component with permission mappings.

**Request Body:**

```typescript
{
  componentId: string;              // Unique identifier
  componentType: ComponentType;     // Type (navigation, button, etc.)
  moduleId: string;                 // Parent module
  featureId?: string;               // Optional feature grouping
  permissions: {
    all?: string[];                 // All required (AND logic)
    any?: string[];                 // At least one required (OR logic)
  };
  metadata?: {
    label?: string;                 // Display label
    icon?: string;                  // Icon name/path
    route?: string;                 // Route path (for navigation)
    description?: string;           // Description
    [key: string]: any;             // Additional metadata
  };
}
```

**Example - Navigation Item:**

```bash
curl -X POST https://dev.leadconnectorhq.com/components/register \
  -H "Content-Type: application/json" \
  -d '{
    "componentId": "nav.payments.invoices",
    "componentType": "navigation",
    "moduleId": "payments",
    "featureId": "invoices",
    "permissions": {
      "any": [
        "category:payments.module:invoice.feature:invoice.permission:view",
        "category:payments.module:invoice.feature:invoice.permission:admin"
      ]
    },
    "metadata": {
      "label": "Invoices",
      "icon": "file-invoice",
      "route": "/payments/invoices"
    }
  }'
```

**Example - Action Button:**

```bash
curl -X POST https://dev.leadconnectorhq.com/components/register \
  -H "Content-Type: application/json" \
  -d '{
    "componentId": "btn.payments.invoices.create",
    "componentType": "button",
    "moduleId": "payments",
    "featureId": "invoices",
    "permissions": {
      "all": [
        "category:payments.module:invoice.feature:invoice.permission:view"
      ],
      "any": [
        "category:payments.module:invoice.feature:invoice.permission:create",
        "category:payments.module:invoice.feature:invoice.permission:admin"
      ]
    },
    "metadata": {
      "label": "Create Invoice",
      "icon": "plus-circle",
      "action": "create"
    }
  }'
```

**Response:**

```json
{
  "message": "Registered"
}
```

---

## 10.4 List Components

### GET /components/list

List all registered components with optional filtering.

**Query Parameters:**

| Parameter   | Type   | Required | Description          |
| ----------- | ------ | -------- | -------------------- |
| `moduleId`  | string | No       | Filter by module ID  |
| `featureId` | string | No       | Filter by feature ID |

**Example:**

```bash
# List all components
curl -X GET https://dev.leadconnectorhq.com/components/list

# List components in a module
curl -X GET "https://dev.leadconnectorhq.com/components/list?moduleId=payments"

# List components in a feature
curl -X GET "https://dev.leadconnectorhq.com/components/list?featureId=invoices"
```

**Response:**

```json
[
  {
    "id": "doc_123",
    "componentId": "btn.payments.invoices.create",
    "componentType": "button",
    "moduleId": "payments",
    "featureId": "invoices",
    "permissions": {
      "all": [
        "category:payments.module:invoice.feature:invoice.permission:view"
      ],
      "any": [
        "category:payments.module:invoice.feature:invoice.permission:create",
        "category:payments.module:invoice.feature:invoice.permission:admin"
      ]
    },
    "metadata": {
      "label": "Create Invoice",
      "icon": "plus-circle"
    },
    "isActive": true
  }
]
```

---

## 10.5 Permission Expression Logic

Components support flexible permission requirements using AND/OR logic.

### AND Logic (all)

User must have **ALL** permissions in the `all` array:

```json
{
  "permissions": {
    "all": [
      "category:payments.module:invoice.feature:invoice.permission:view",
      "category:payments.module:invoice.feature:invoice.permission:create"
    ]
  }
}
```

**Result:** User needs BOTH view AND create.

---

### OR Logic (any)

User must have **AT LEAST ONE** permission in the `any` array:

```json
{
  "permissions": {
    "any": [
      "category:payments.module:invoice.feature:invoice.permission:create",
      "category:payments.module:invoice.feature:invoice.permission:admin"
    ]
  }
}
```

**Result:** User needs EITHER create OR admin.

---

### Combined Logic (all + any)

User must satisfy **BOTH** conditions:

```json
{
  "permissions": {
    "all": ["category:payments.module:invoice.feature:invoice.permission:view"],
    "any": [
      "category:payments.module:invoice.feature:invoice.permission:create",
      "category:payments.module:invoice.feature:invoice.permission:edit",
      "category:payments.module:invoice.feature:invoice.permission:admin"
    ]
  }
}
```

**Result:** User needs view AND (create OR edit OR admin).

---

### Truth Table

| all: [A, B] | any: [C, D] | User Has | Result   |
| ----------- | ----------- | -------- | -------- |
| ✅          | ✅          | A, B, C  | ✅ Allow |
| ✅          | ✅          | A, B, D  | ✅ Allow |
| ✅          | ❌          | A, B     | ❌ Deny  |
| ❌          | ✅          | A, C     | ❌ Deny  |

---

## 10.6 Frontend Integration

### React Hook Example

```typescript
import { useState, useEffect } from 'react'

export function useComponents(moduleId?: string, featureId?: string) {
  const [components, setComponents] = useState([])
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    const fetchComponents = async () => {
      let url = '/components/list'
      const params = new URLSearchParams()

      if (moduleId) params.append('moduleId', moduleId)
      if (featureId) params.append('featureId', featureId)

      if (params.toString()) url += `?${params.toString()}`

      const response = await fetch(url)
      const data = await response.json()
      setComponents(data)
      setLoading(false)
    }

    fetchComponents()
  }, [moduleId, featureId])

  return { components, loading }
}
```

---

### Permission Check Hook

```typescript
export function usePermissionCheck(
  userPermissions: string[],
  required: { all?: string[]; any?: string[] },
) {
  // Check ALL requirements
  const allMatch =
    !required.all ||
    required.all.every((perm) => userPermissions.includes(perm))

  // Check ANY requirements
  const anyMatch =
    !required.any || required.any.some((perm) => userPermissions.includes(perm))

  return allMatch && anyMatch
}
```

---

### Dynamic Navigation Example

```typescript
function DynamicNavigation() {
  const { components } = useComponents('payments')
  const userPermissions = useUserPermissions()

  const visibleNavItems = components
    .filter((c) => c.componentType === 'navigation')
    .filter((c) => usePermissionCheck(userPermissions, c.permissions))

  return (
    <nav>
      {visibleNavItems.map((item) => (
        <NavItem
          key={item.componentId}
          label={item.metadata?.label}
          icon={item.metadata?.icon}
          route={item.metadata?.route}
        />
      ))}
    </nav>
  )
}
```

---

### Conditional Button Rendering

```typescript
function InvoiceActions() {
  const { components } = useComponents('payments', 'invoices')
  const userPermissions = useUserPermissions()

  const createButton = components.find(
    (c) => c.componentId === 'btn.payments.invoices.create',
  )

  const canCreate =
    createButton &&
    usePermissionCheck(userPermissions, createButton.permissions)

  return (
    <div>
      {canCreate && <button onClick={handleCreate}>Create Invoice</button>}
    </div>
  )
}
```

---

## 10.7 Common Use Cases

### Use Case 1: Navigation Menu

Register navigation items that hide based on permissions:

```typescript
const navItems = [
  {
    componentId: 'nav.payments.invoices',
    componentType: 'navigation',
    moduleId: 'payments',
    permissions: {
      any: ['category:payments.module:invoice.feature:invoice.permission:view'],
    },
    metadata: { label: 'Invoices', route: '/invoices' },
  },
  {
    componentId: 'nav.crm.contacts',
    componentType: 'navigation',
    moduleId: 'crm',
    permissions: {
      any: ['category:crm.module:core.feature:contacts.permission:view'],
    },
    metadata: { label: 'Contacts', route: '/contacts' },
  },
]

// Register all
for (const item of navItems) {
  await registerComponent(item)
}
```

---

### Use Case 2: Action Buttons

Control button visibility:

```typescript
// Create button
await registerComponent({
  componentId: 'btn.payments.invoices.create',
  componentType: 'button',
  moduleId: 'payments',
  permissions: {
    any: [
      'category:payments.module:invoice.feature:invoice.permission:create',
      'category:payments.module:invoice.feature:invoice.permission:admin',
    ],
  },
  metadata: { label: 'Create', action: 'create' },
})

// Delete button - admin only
await registerComponent({
  componentId: 'btn.payments.invoices.delete',
  componentType: 'button',
  moduleId: 'payments',
  permissions: {
    all: ['category:payments.module:invoice.feature:invoice.permission:admin'],
  },
  metadata: { label: 'Delete', action: 'delete' },
})
```

---

### Use Case 3: Page-Level Access

Control access to entire pages:

```typescript
await registerComponent({
  componentId: 'page.settings.billing',
  componentType: 'page',
  moduleId: 'settings',
  permissions: {
    all: ['category:settings.module:billing.feature:billing.permission:view'],
  },
  metadata: {
    label: 'Billing Settings',
    route: '/settings/billing',
  },
})
```

---

### Use Case 4: Feature Flags

Use components as feature flags:

```typescript
await registerComponent({
  componentId: 'widget.dashboard.new-analytics',
  componentType: 'widget',
  moduleId: 'dashboard',
  permissions: {
    any: ['category:dashboard.module:analytics.feature:beta.permission:access'],
  },
  metadata: { label: 'New Analytics Dashboard' },
})
```

---

## 10.8 Best Practices

### 1. Consistent Naming

```typescript
// ✅ Good
{
  componentId: 'btn.payments.invoices.create',
  componentType: 'button',
  moduleId: 'payments',
  featureId: 'invoices'
}

// ❌ Bad
{
  componentId: 'createInvoiceButton',
  componentType: 'button'
}
```

---

### 2. Meaningful Metadata

```typescript
// ✅ Good
{
  metadata: {
    label: 'Create Invoice',
    icon: 'plus-circle',
    description: 'Create a new invoice document',
    action: 'create',
    shortcut: 'Ctrl+N'
  }
}

// ❌ Bad
{
  metadata: { label: 'Create' }
}
```

---

### 3. Logical Permission Groups

```typescript
// ✅ Good
{
  permissions: {
    all: ['module:payments.permission:core.access'],
    any: [
      'module:payments.permission:invoices.create',
      'module:payments.permission:invoices.admin'
    ]
  }
}

// ❌ Bad - Redundant
{
  permissions: {
    all: [
      'module:payments.permission:invoices.view',
      'module:payments.permission:invoices.admin'  // Admin implies view
    ]
  }
}
```

---

### 4. Always Include Feature ID

```typescript
// ✅ Good
{
  componentId: 'btn.payments.invoices.create',
  moduleId: 'payments',
  featureId: 'invoices'
}

// ⚠️ Acceptable but less organized
{
  componentId: 'btn.payments.generic-action',
  moduleId: 'payments'
  // No featureId
}
```

---

## 10.9 Complete Registration Example

```typescript
// 1. Register navigation item
await fetch('/components/register', {
  method: 'POST',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({
    componentId: 'nav.payments.invoices',
    componentType: 'navigation',
    moduleId: 'payments',
    featureId: 'invoices',
    permissions: {
      any: ['category:payments.module:invoice.feature:invoice.permission:view'],
    },
    metadata: {
      label: 'Invoices',
      icon: 'file-invoice',
      route: '/payments/invoices',
    },
  }),
})

// 2. Register create button
await fetch('/components/register', {
  method: 'POST',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({
    componentId: 'btn.payments.invoices.create',
    componentType: 'button',
    moduleId: 'payments',
    featureId: 'invoices',
    permissions: {
      all: ['category:payments.module:invoice.feature:invoice.permission:view'],
      any: [
        'category:payments.module:invoice.feature:invoice.permission:create',
        'category:payments.module:invoice.feature:invoice.permission:admin',
      ],
    },
    metadata: {
      label: 'Create Invoice',
      icon: 'plus',
      action: 'create',
    },
  }),
})

// 3. List components
const response = await fetch('/components/list?moduleId=payments')
const components = await response.json()

// 4. Filter by user permissions
const userPerms = getUserPermissions()
const visible = components.filter((comp) => {
  const allMatch =
    !comp.permissions.all ||
    comp.permissions.all.every((p) => userPerms.includes(p))
  const anyMatch =
    !comp.permissions.any ||
    comp.permissions.any.some((p) => userPerms.includes(p))
  return allMatch && anyMatch
})
```

---

## 10.10 Troubleshooting

### Component Not Showing

```bash
# Verify registration
curl -X GET "https://dev.leadconnectorhq.com/components/list" | grep "componentId"

# Check filters
curl -X GET "https://dev.leadconnectorhq.com/components/list?moduleId=payments"
```

---

### Permission Logic Issues

```typescript
// Debug permission evaluation
const userPerms = ['perm1', 'perm2']
const required = { all: ['perm1'], any: ['perm3', 'perm4'] }

const allMatch = required.all.every((p) => userPerms.includes(p)) // true
const anyMatch = required.any.some((p) => userPerms.includes(p)) // false

console.log('Result:', allMatch && anyMatch) // false
```

---

## 10.11 Related Documentation

- **Features API** - See Page 9
- **RBAC API** - See Page 8
- **Complete Documentation** - `/apps/feature-permissions/documentation/COMPONENTS_API_REFERENCE.md`

---

**Need Help?** Contact the Feature Permissions Team
**Full Documentation:** `/apps/feature-permissions/documentation/`
