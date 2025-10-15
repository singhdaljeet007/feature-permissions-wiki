# Features and Components APIs

**Complete guide to Features and Components management**

---

## Overview

The Feature Permissions Framework includes three main modules:

1. **RBAC** - Role-based access control with JWT authentication
2. **Features** - Hierarchical feature organization (Category → Module → Feature)
3. **Components** - UI component registration with permission-based visibility

---

## Features API

### What is it?

The Features API provides a hierarchical system for organizing application features:

```
Category (e.g., "Payments")
  │
  ├── Module (e.g., "Invoice Management")
  │     │
  │     └── Feature (e.g., "Create Invoice")
  │           ├── Legacy Permissions: ["invoices_create"]
  │           └── Permission Tokens: ["category:payments..."]
```

### Key Endpoints

```bash
# List categories
GET /features/categories

# List modules
GET /features/modules?categoryId=payments

# List/search features
GET /features/list
GET /features/search?categoryId=payments&moduleId=invoice

# Create feature
POST /features
{
  "categoryId": "payments",
  "categoryName": "Payments",
  "moduleId": "invoice",
  "moduleName": "Invoice Management",
  "featureId": "invoice",
  "featureName": "Invoices",
  "featureType": "saas_product",
  "permissions": ["invoices_enabled"],
  "permissionTokens": ["category:payments..."]
}

# Manage permission tokens
POST   /features/permission-tokens/:featureId
DELETE /features/permission-tokens/:featureId
PUT    /features/permission-tokens/:featureId
```

### Use Cases

- **Organize Features:** Group features by category and module
- **Gradual Migration:** Support both legacy and RBAC permissions
- **Feature Discovery:** Search and filter features
- **Permission Management:** Add/remove/update permission tokens

---

## Components API

### What is it?

The Components API enables registration of UI components (buttons, navigation, pages, tabs, forms) with permission-based visibility control.

### Component Types

| Type         | ID Format                         | Example                        |
| ------------ | --------------------------------- | ------------------------------ |
| `navigation` | `nav.{module}.{feature}`          | `nav.payments.invoices`        |
| `button`     | `btn.{module}.{feature}.{action}` | `btn.payments.invoices.create` |
| `page`       | `page.{module}.{feature}`         | `page.payments.invoices.list`  |
| `tab`        | `tab.{module}.{feature}.{name}`   | `tab.crm.contacts.details`     |
| `form`       | `form.{module}.{feature}.{name}`  | `form.crm.contacts.edit`       |

### Key Endpoints

```bash
# Register component
POST /components/register
{
  "componentId": "nav.payments.invoices",
  "componentType": "navigation",
  "moduleId": "payments",
  "featureId": "invoices",
  "permissions": {
    "any": ["category:payments.module:invoice.feature:invoice.permission:view"]
  },
  "metadata": {
    "label": "Invoices",
    "icon": "file-invoice",
    "route": "/payments/invoices",
    "order": 1
  }
}

# List components
GET /components/list
GET /components/list?moduleId=payments
GET /components/list?featureId=invoices
```

### Permission Logic

**AND Logic (`all`)** - User must have ALL permissions:

```json
{
  "permissions": {
    "all": ["perm1", "perm2"]
  }
}
```

**OR Logic (`any`)** - User must have AT LEAST ONE permission:

```json
{
  "permissions": {
    "any": ["perm1", "perm2"]
  }
}
```

**Combined Logic** - User must satisfy BOTH:

```json
{
  "permissions": {
    "all": ["perm1"],
    "any": ["perm2", "perm3"]
  }
}
```

### Use Cases

- **Dynamic Navigation:** Hide/show menu items based on permissions
- **Conditional Buttons:** Show create/edit/delete buttons only to authorized users
- **Form Field Security:** Hide sensitive fields from unauthorized users
- **Feature Flags:** Use components as feature flags for beta features
- **Page Access Control:** Control access to entire pages

---

## Frontend Integration

### React Hook - Use Features

```typescript
export function useFeatures(categoryId?: string) {
  const [features, setFeatures] = useState([])
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    const url = categoryId
      ? `/features/search?categoryId=${categoryId}`
      : '/features/list'

    fetch(url)
      .then((r) => r.json())
      .then((data) => {
        setFeatures(data)
        setLoading(false)
      })
  }, [categoryId])

  return { features, loading }
}
```

### React Hook - Use Components

```typescript
export function useComponents(moduleId?: string) {
  const [components, setComponents] = useState([])
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    let url = '/components/list'
    if (moduleId) url += `?moduleId=${moduleId}`

    fetch(url)
      .then((r) => r.json())
      .then((data) => {
        setComponents(data)
        setLoading(false)
      })
  }, [moduleId])

  return { components, loading }
}
```

### Permission Check Hook

```typescript
export function usePermissionCheck(
  userPermissions: string[],
  required: { all?: string[]; any?: string[] },
): boolean {
  const allMatch =
    !required.all || required.all.every((p) => userPermissions.includes(p))

  const anyMatch =
    !required.any || required.any.some((p) => userPermissions.includes(p))

  return allMatch && anyMatch
}
```

### Dynamic Navigation Example

```typescript
function DynamicNavigation() {
  const { components } = useComponents('payments')
  const userPermissions = useUserPermissions()

  const navItems = components
    .filter((c) => c.componentType === 'navigation')
    .filter((c) => usePermissionCheck(userPermissions, c.permissions))
    .sort((a, b) => (a.metadata?.order || 0) - (b.metadata?.order || 0))

  return (
    <nav>
      {navItems.map((item) => (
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

## Best Practices

### Features API

1. **Use consistent naming:** kebab-case for IDs, Title Case for names
2. **Align permission tokens:** Match tokens to feature hierarchy
3. **Support both systems:** Include both legacy and RBAC during migration
4. **Add descriptions:** Make features self-documenting

### Components API

1. **Follow naming conventions:** Use standardized component ID format
2. **Provide rich metadata:** Include labels, icons, routes, descriptions
3. **Use logical permissions:** Group related permissions with AND/OR logic
4. **Include feature ID:** Better organization and filtering
5. **Set display order:** Control navigation menu order

---

## Complete Example

### Register a Full Feature Set

```bash
# 1. Create feature
curl -X POST /features \
  -d '{
    "categoryId": "crm",
    "categoryName": "CRM",
    "moduleId": "contacts",
    "moduleName": "Contact Management",
    "featureId": "contacts",
    "featureName": "Contacts",
    "permissions": ["contacts_enabled"],
    "permissionTokens": [
      "category:crm.module:core.feature:contacts.permission:view",
      "category:crm.module:core.feature:contacts.permission:create"
    ]
  }'

# 2. Register navigation
curl -X POST /components/register \
  -d '{
    "componentId": "nav.crm.contacts",
    "componentType": "navigation",
    "moduleId": "crm",
    "permissions": {"any": ["category:crm...permission:view"]},
    "metadata": {"label": "Contacts", "route": "/contacts"}
  }'

# 3. Register create button
curl -X POST /components/register \
  -d '{
    "componentId": "btn.crm.contacts.create",
    "componentType": "button",
    "moduleId": "crm",
    "permissions": {"any": ["category:crm...permission:create"]},
    "metadata": {"label": "Create Contact", "action": "create"}
  }'
```

---

## Related Documentation

- **[Features API Extended](Features-API-Extended)** - Complete Features API docs
- **[Components API Extended](Components-API-Extended)** - Complete Components API docs
- **[Complete API Reference](Complete-API-Reference)** - All APIs
- **[RBAC Core](RBAC-Core)** - RBAC system documentation
- **[Quick Reference](Quick-Reference)** - Command cheat sheet

---

**Questions?** Check the complete documentation in the repository.
