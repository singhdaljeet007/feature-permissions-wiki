# Navigation Migration Guide - Hardcoded to Dynamic RBAC

**Migrate your 14,000-line navigation.ts to dynamic, permission-controlled navigation**

---

## ⚡ Quick Start (3 Steps, 5 Minutes)

### Step 1: Export Navigation

```bash
cd apps/feature-permissions/documentation/examples
# Edit export-navigation-helper.js and paste your navigation arrays
node export-navigation-helper.js
```

### Step 2: Run Migration

```bash
npx ts-node apps/feature-permissions/src/rbac/migration/migrate-from-json.ts
```

### Step 3: Verify

```bash
curl https://dev.leadconnectorhq.com/rbac/components | jq 'length'  # Should show 400-600
curl "https://dev.leadconnectorhq.com/rbac/ui/navigation?principalType=user&principalId=usr_test&scopeChain=%5B%7B%22scopeType%22%3A%22global%22%7D%5D&scope=location"
```

**Done!** Your navigation is now dynamic. See [Frontend Integration](#frontend-integration) below to use it.

---

## 📋 Detailed Overview

This guide will help you migrate your existing hardcoded navigation structure from `/Users/daljeetsingh/Highlevel/spm-ts/src/util/navigation.ts` to the new dynamic RBAC-based system.

### What Will Change

**Before (Hardcoded):**

```typescript
// navigation.ts - 14,000+ lines of hardcoded configuration
const locationNavigation = [
  {
    name: 'Payments',
    enabled: true,
    permissions: { all: ['payments_enabled'] },
    children: [
      { name: 'Invoices', permissions: { all: ['invoice_enabled'] } },
      // ... more hardcoded items
    ],
  },
]
```

**After (Dynamic):**

```typescript
// Fetched from backend based on user permissions
const navigation = await fetchNavigation(userId, locationId)
// Returns only what user can access, in correct order
```

---

## 🚀 Quick Start Migration

### Step 1: Export Navigation to JSON

Create a simple Node script to export your navigation data:

```bash
# Create export script
cat > export-navigation.js << 'EOF'
const fs = require('fs');

// Import your navigation data
// Since your navigation.ts is TypeScript, you'll need to either:
// 1. Manually copy the data, or
// 2. Build it first and import the compiled version

const locationNavigation = [
  // Copy your locationNavigation array here
];

const agencyNavigation = [
  // Copy your agencyNavigation array here
];

// Save to JSON files
fs.writeFileSync(
  'location-navigation.json',
  JSON.stringify(locationNavigation, null, 2)
);

fs.writeFileSync(
  'agency-navigation.json',
  JSON.stringify(agencyNavigation, null, 2)
);

console.log('✅ Navigation exported to JSON files');
EOF

# Run the export
node export-navigation.js
```

**OR** manually create JSON files from your navigation data.

### Step 2: Place JSON Files

```bash
# Create data directory
mkdir -p apps/feature-permissions/data

# Move the JSON files
mv location-navigation.json apps/feature-permissions/data/
mv agency-navigation.json apps/feature-permissions/data/
```

### Step 3: Run the Migration

```bash
# Run migration from JSON files
npx ts-node apps/feature-permissions/src/rbac/migration/migrate-from-json.ts

# Or specify custom paths
npx ts-node apps/feature-permissions/src/rbac/migration/migrate-from-json.ts \
  path/to/location-navigation.json \
  path/to/agency-navigation.json
```

### Step 4: Verify Migration

```bash
# Check registered components
curl https://dev.leadconnectorhq.com/rbac/components | jq '. | length'

# Check components by module
curl "https://dev.leadconnectorhq.com/rbac/components?moduleId=payments" | jq '.'

# Test navigation endpoint
curl "https://dev.leadconnectorhq.com/rbac/ui/navigation?principalType=user&principalId=usr_test&scopeChain=%5B%7B%22scopeType%22%3A%22global%22%7D%5D&scope=location" | jq '.'
```

---

## 📖 Detailed Migration Guide

### Understanding the Migration

The migration script does the following:

1. **Reads** your legacy navigation structure
2. **Converts** old boolean permissions to new token-based permissions
3. **Extracts** metadata (labels, icons, routes, badges, order)
4. **Registers** each component in Firestore
5. **Preserves** hierarchical relationships (parent-child)
6. **Maps** legacy permissions to new RBAC tokens

### Permission Mapping

category:{categoryId}.module:{moduleId}.feature:{featureId}.permission:{access}
The migration automatically maps your old permissions to new ones:

| Old Permission      | New Permission Token                                                         |
| ------------------- | ---------------------------------------------------------------------------- |
| `payments_enabled`  | `category:payments.module:core.read`, `category:payments.module:core.view`   |
| `invoice_enabled`   | `category:payments.module:invoices.view`                                     |
| `contacts_enabled`  | `module:crm.permission:contacts.view`, `module:crm.permission:contacts.read` |
| `workflows_enabled` | `module:workflows.permission:flows.view`                                     |
| ...                 | ...                                                                          |

**Full mapping:** See `apps/feature-permissions/src/rbac/migration/legacy-permission-mapping.ts`

### User Scope Mapping

| Old User Scope       | New Permission Token                                                                  |
| -------------------- | ------------------------------------------------------------------------------------- |
| `payments.write`     | `category:payments.module:core.permission:view`, `category:payments.module:core.edit` |
| `contacts.write`     | `module:crm.permission:contacts.view`, `module:crm.permission:contacts.edit`          |
| `workflows.readonly` | `module:workflows.permission:flows.view`                                              |
| ...                  | ...                                                                                   |

---

## 🔧 Manual Migration (Alternative)

If you prefer manual control or have custom requirements:

### 1. Create Migration Script with Your Data

```typescript
// apps/feature-permissions/src/rbac/migration/my-custom-migration.ts
import { NestFactory } from '@nestjs/core'
import { FeaturePermissionsModule } from '../../app.module'
import { RbacService } from '../rbac.service'

async function migrateMyNavigation() {
  const app = await NestFactory.createApplicationContext(
    FeaturePermissionsModule,
  )
  const rbacService = app.get(RbacService)

  // Manually register your navigation items
  await rbacService.upsertComponentPermission({
    componentId: 'nav.payments',
    componentType: 'nav',
    moduleId: 'payments',
    permissions: {
      any: ['category:payments.module:core.permission:core.read'],
    },
    meta: {
      label: 'Payments',
      icon: 'https://cdn.msgsndr.com/sidebar-v2/icon_payments.svg',
      route: '/payments',
      order: 7,
      scope: 'location',
      hasChildren: true,
    },
    isActive: true,
  })

  // Register Invoices tab
  await rbacService.upsertComponentPermission({
    componentId: 'tab.payments.invoices',
    componentType: 'tab',
    moduleId: 'payments',
    featureId: 'invoices',
    permissions: {
      any: ['category:payments.module:core.permission:invoices.view'],
    },
    meta: {
      label: 'Invoices & Estimates',
      route: '/payments/invoices',
      order: 1,
      parentId: 'nav.payments',
      badgeText: 'New',
      badgeColor: 'blue',
    },
    isActive: true,
  })

  // ... register more components

  console.log('✅ Migration complete')
  await app.close()
}

migrateMyNavigation()
```

### 2. Run Your Custom Migration

```bash
npx ts-node apps/feature-permissions/src/rbac/migration/my-custom-migration.ts
```

---

## 🎯 Migration Results

After migration, you'll have all your navigation items registered in Firestore with:

✅ **Component ID:** Unique identifier (e.g., `nav.payments`, `tab.payments.invoices`)
✅ **Type:** nav, tab, page, divider
✅ **Module:** Automatically detected module association
✅ **Permissions:** Converted to new token format
✅ **Metadata:** Labels, icons, routes, badges, order
✅ **Hierarchy:** Parent-child relationships preserved
✅ **Visibility:** Can be toggled via API
✅ **Ordering:** Can be changed without code deployment

### Example Registered Component

```json
{
  "componentId": "tab.payments.invoices",
  "componentType": "tab",
  "moduleId": "payments",
  "featureId": "invoices",
  "permissions": {
    "all": [],
    "any": ["category:payments.module:core.permission:invoices.view"]
  },
  "meta": {
    "label": "Invoices & Estimates",
    "icon": null,
    "route": "/payments/invoices",
    "routeName": "payment-products-list-invoices",
    "order": 1,
    "parentId": "nav.payments",
    "badgeText": "New",
    "badgeColor": "blue",
    "scope": "location",
    "isVisible": true
  },
  "isActive": true,
  "deleted": false,
  "date_added": "2025-10-10T...",
  "date_updated": "2025-10-10T..."
}
```

---

## 🌐 Frontend Integration

Once migrated, update your frontend to use dynamic navigation:

### 1. Create Navigation Hook

```typescript
// hooks/useDynamicNavigation.ts
import { useState, useEffect } from 'react'
import { useAuth } from './useAuth'

export function useDynamicNavigation(
  scope: 'location' | 'agency' = 'location',
) {
  const { user, tokens } = useAuth()
  const [navigation, setNavigation] = useState([])
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    async function fetchNav() {
      if (!user) return

      const scopeChain = JSON.stringify([
        { scopeType: 'location', scopeId: user.locationId },
        { scopeType: 'global' },
      ])

      const response = await fetch(
        `/rbac/ui/navigation?` +
          `principalType=user&` +
          `principalId=${user.id}&` +
          `scopeChain=${encodeURIComponent(scopeChain)}&` +
          `scope=${scope}`,
        {
          headers: { Authorization: `Bearer ${tokens.accessToken}` },
        },
      )

      const data = await response.json()
      setNavigation(data)
      setLoading(false)
    }

    fetchNav()
  }, [user, scope])

  return { navigation, loading }
}
```

### 2. Create Dynamic Navigation Component

```typescript
// components/Sidebar/DynamicSidebar.tsx
import React from 'react'
import { useDynamicNavigation } from '../../hooks/useDynamicNavigation'
import { NavigationItem } from './NavigationItem'

export function DynamicSidebar({ scope = 'location' }) {
  const { navigation, loading } = useDynamicNavigation(scope)

  if (loading) {
    return <SidebarSkeleton />
  }

  return (
    <aside className="sidebar">
      {navigation.map((item) => (
        <NavigationItem key={item.componentId} item={item} />
      ))}
    </aside>
  )
}

function NavigationItem({ item }) {
  const [children, setChildren] = useState([])
  const [expanded, setExpanded] = useState(false)

  // Fetch children on expand
  const loadChildren = async () => {
    if (!item.meta.hasChildren) return

    const response = await fetch(
      `/rbac/ui/navigation/${item.componentId}/children?...`,
    )
    const data = await response.json()
    setChildren(data)
  }

  return (
    <div className="nav-item">
      <Link
        to={item.meta.route}
        onClick={() => item.meta.hasChildren && loadChildren()}
      >
        {item.meta.icon && <Icon src={item.meta.icon} />}
        <span>{item.meta.label}</span>
        {item.meta.badgeText && (
          <Badge color={item.meta.badgeColor}>{item.meta.badgeText}</Badge>
        )}
      </Link>

      {expanded && children.length > 0 && (
        <div className="nav-children">
          {children.map((child) => (
            <NavigationItem key={child.componentId} item={child} />
          ))}
        </div>
      )}
    </div>
  )
}
```

### 3. Replace Hardcoded Navigation

```typescript
// Before
import { locationNavigation } from '@/util/navigation'

function App() {
  return <Sidebar navigation={locationNavigation} />
}

// After
import { DynamicSidebar } from '@/components/Sidebar/DynamicSidebar'

function App() {
  return <DynamicSidebar scope="location" />
}
```

---

## 🔄 Incremental Migration Strategy

You don't have to migrate everything at once! Here's a phased approach:

### Phase 1: Migrate Payments Module Only

```typescript
// Only migrate payments section
const paymentsNavigation = locationNavigation.filter(
  (item) => item.meta === 'payments',
)

await migrateNavigation(paymentsNavigation, 'location')
```

### Phase 2: Dual Operation (Old + New)

```typescript
// Show old navigation by default, new for specific users
function Sidebar() {
  const { user } = useAuth()
  const useDynamicNav = user.betaFeatures?.includes('dynamic-navigation')

  if (useDynamicNav) {
    return <DynamicSidebar scope="location" />
  }

  return <LegacySidebar navigation={locationNavigation} />
}
```

### Phase 3: Gradual Rollout

```typescript
// Feature flag approach
const DYNAMIC_NAV_ENABLED = process.env.DYNAMIC_NAV_ENABLED === 'true'

if (DYNAMIC_NAV_ENABLED) {
  return <DynamicSidebar />
}
```

### Phase 4: Full Migration

Once tested, remove old navigation completely!

---

## 🎛️ Managing Navigation Post-Migration

### Update Component Order

```bash
# Change order via API
curl -X POST https://dev.leadconnectorhq.com/rbac/ui/components/bulk-update-order \
  -H "Content-Type: application/json" \
  -d '[
    {"componentId": "tab.payments.invoices", "order": 1},
    {"componentId": "tab.payments.orders", "order": 2},
    {"componentId": "tab.payments.subscriptions", "order": 3}
  ]'
```

### Toggle Visibility

```bash
# Hide a component without deleting it
curl -X PUT https://dev.leadconnectorhq.com/rbac/ui/components/tab.payments.products/visibility \
  -H "Content-Type: application/json" \
  -d '{"isVisible": false}'

# Show it again
curl -X PUT https://dev.leadconnectorhq.com/rbac/ui/components/tab.payments.products/visibility \
  -H "Content-Type: application/json" \
  -d '{"isVisible": true}'
```

### Add New Navigation Item

```bash
# Add a new tab dynamically
curl -X POST https://dev.leadconnectorhq.com/rbac/components \
  -H "Content-Type: application/json" \
  -d '{
    "componentId": "tab.payments.refunds",
    "componentType": "tab",
    "moduleId": "payments",
    "featureId": "refunds",
    "permissions": {
      "any": ["category:payments.module:core.permission:refunds.view"]
    },
    "meta": {
      "label": "Refunds",
      "route": "/payments/refunds",
      "order": 11,
      "parentId": "nav.payments",
      "badgeText": "New",
      "badgeColor": "green"
    },
    "isActive": true
  }'
```

---

## 📊 Verify Migration

### Check Total Components

```bash
curl https://dev.leadconnectorhq.com/rbac/components | jq 'length'
# Expected: 200+ components (based on your navigation size)
```

### Check by Module

```bash
# Payments components
curl "https://dev.leadconnectorhq.com/rbac/components?moduleId=payments" | jq 'length'

# CRM components
curl "https://dev.leadconnectorhq.com/rbac/components?moduleId=crm" | jq 'length'
```

### Check Navigation Structure

```bash
# Get top-level navigation (location scope)
curl "https://dev.leadconnectorhq.com/rbac/ui/navigation?\
principalType=user&\
principalId=usr_test&\
scopeChain=%5B%7B%22scopeType%22%3A%22global%22%7D%5D&\
scope=location" | jq '.'

# Get children of Payments nav
curl "https://dev.leadconnectorhq.com/rbac/ui/navigation/nav.payments/children?\
principalType=user&\
principalId=usr_test&\
scopeChain=%5B%7B%22scopeType%22%3A%22global%22%7D%5D" | jq '.'
```

---

## 🔍 Troubleshooting

### Issue: Migration script can't find navigation data

**Solution:**

1. Ensure JSON files exist in the correct location
2. Check file paths in the command
3. Verify JSON is valid (use `jq . < file.json`)

### Issue: Some components not showing up

**Solution:**

1. Check if they were skipped (disabled items are skipped)
2. Verify permissions were mapped correctly
3. Check Firestore for the component
4. Review migration logs for errors

### Issue: Permission mapping not correct

**Solution:**

1. Check `legacy-permission-mapping.ts` for your permission
2. Add custom mappings if needed:

```typescript
// Add to LEGACY_TO_NEW_PERMISSION_MAP
export const LEGACY_TO_NEW_PERMISSION_MAP: Record<string, string[]> = {
  // ... existing mappings
  my_custom_permission: ['module:custom.permission:feature.view'],
}
```

3. Re-run migration

### Issue: Ordering is wrong

**Solution:**

```bash
# Update order in bulk
curl -X POST https://dev.leadconnectorhq.com/rbac/ui/components/bulk-update-order \
  -H "Content-Type: application/json" \
  -d '[
    {"componentId": "tab.payments.invoices", "order": 1},
    {"componentId": "tab.payments.documents", "order": 2}
  ]'
```

---

## 🎨 Customization Guide

### Add Custom Permission Mappings

If you have custom permissions not in the default mapping:

```typescript
// apps/feature-permissions/src/rbac/migration/legacy-permission-mapping.ts

// Add to the mapping object
export const LEGACY_TO_NEW_PERMISSION_MAP: Record<string, string[]> = {
  // ... existing mappings

  // Add your custom mappings
  my_custom_feature_enabled: ['module:mymodule.permission:feature.view'],
  another_custom_perm: [
    'module:other.permission:resource.view',
    'module:other.permission:resource.edit',
  ],
}
```

### Customize Module Detection

```typescript
// apps/feature-permissions/src/rbac/migration/legacy-permission-mapping.ts

export function detectModuleId(meta: string, routeName?: string): string {
  const metaLower = meta.toLowerCase()

  // Add your custom module detection logic
  if (metaLower.includes('mycustom')) return 'mycustom'
  if (metaLower.includes('special')) return 'special-module'

  // ... existing logic

  return 'core' // default
}
```

### Pre-Process Navigation Data

```typescript
// Clean up or transform navigation data before migration
function preprocessNavigation(items: any[]) {
  return items.map((item) => ({
    ...item,
    // Add custom transformations
    meta: item.meta.toLowerCase(),
    // Override permissions
    permissions: {
      all: ['module:core.permission:access'],
      any: [],
    },
  }))
}

const cleaned = preprocessNavigation(locationNavigation)
await migrateNavigation(cleaned, 'location')
```

---

## 📝 New API Endpoints Available

After migration, these new endpoints become available:

### Get Navigation

```http
GET /rbac/ui/navigation
  ?principalType=user
  &principalId=usr_123
  &scopeChain=[{"scopeType":"location","scopeId":"loc_456"}]
  &scope=location
```

### Get Navigation Children

```http
GET /rbac/ui/navigation/nav.payments/children
  ?principalType=user
  &principalId=usr_123
  &scopeChain=[...]
```

### Get Tabs

```http
GET /rbac/ui/tabs/nav.payments
  ?principalType=user
  &principalId=usr_123
  &scopeChain=[...]
```

### Bulk Update Order

```http
POST /rbac/ui/components/bulk-update-order
Content-Type: application/json

[
  {"componentId": "tab.payments.invoices", "order": 1},
  {"componentId": "tab.payments.orders", "order": 2}
]
```

### Toggle Visibility

```http
PUT /rbac/ui/components/{componentId}/visibility
Content-Type: application/json

{"isVisible": false}
```

---

## 🧪 Testing the Migration

### 1. Test Navigation Endpoint

```bash
# Create a test user with permissions
curl -X POST https://dev.leadconnectorhq.com/rbac/principals \
  -H "Content-Type: application/json" \
  -d '{
    "principalType": "user",
    "principalId": "usr_test_migration",
    "displayName": "Test Migration User"
  }'

# Create a role with all permissions
curl -X POST https://dev.leadconnectorhq.com/rbac/roles \
  -H "Content-Type: application/json" \
  -d '{
    "roleId": "test-full-access",
    "name": "Test Full Access",
    "bindings": [
      "category:payments.module:core.permission:core.read",
      "category:payments.module:core.permission:invoices.view",
      "module:crm.permission:contacts.view"
    ]
  }'

# Grant role to user
curl -X POST https://dev.leadconnectorhq.com/rbac/roles/grant \
  -H "Content-Type: application/json" \
  -d '{
    "principalType": "user",
    "principalId": "usr_test_migration",
    "scopeType": "global",
    "roleId": "test-full-access"
  }'

# Fetch navigation for this user
curl "https://dev.leadconnectorhq.com/rbac/ui/navigation?principalType=user&principalId=usr_test_migration&scopeChain=%5B%7B%22scopeType%22%3A%22global%22%7D%5D&scope=location" | jq '.'
```

### 2. Test Permission Filtering

```bash
# User with limited permissions should see fewer items
curl -X POST https://dev.leadconnectorhq.com/rbac/roles \
  -H "Content-Type: application/json" \
  -d '{
    "roleId": "test-limited",
    "name": "Test Limited",
    "bindings": [
      "category:payments.module:core.permission:invoices.view"
    ]
  }'

curl -X POST https://dev.leadconnectorhq.com/rbac/roles/grant \
  -H "Content-Type: application/json" \
  -d '{
    "principalType": "user",
    "principalId": "usr_test_limited",
    "scopeType": "global",
    "roleId": "test-limited"
  }'

# This should return only navigation items related to invoices
curl "https://dev.leadconnectorhq.com/rbac/ui/navigation?principalType=user&principalId=usr_test_limited&scopeChain=%5B%7B%22scopeType%22%3A%22global%22%7D%5D" | jq '.'
```

---

## 🎯 Complete Example: Payments Module

Based on your screenshot, here's what the migration creates for Payments:

### Main Navigation Item

```json
{
  "componentId": "nav.payments",
  "componentType": "nav",
  "moduleId": "payments",
  "permissions": {
    "any": ["category:payments.module:core.permission:core.read"]
  },
  "meta": {
    "label": "Payments",
    "icon": "https://cdn.msgsndr.com/sidebar-v2/icon_payments.svg",
    "route": "/payments",
    "order": 7,
    "hasChildren": true,
    "scope": "location"
  }
}
```

### Tabs (Children)

```json
[
  {
    "componentId": "tab.payments.invoices",
    "meta": {
      "label": "Invoices & Estimates",
      "order": 1,
      "parentId": "nav.payments",
      "badgeText": "New"
    }
  },
  {
    "componentId": "tab.payments.documents",
    "meta": {
      "label": "Documents & Contracts",
      "order": 2,
      "parentId": "nav.payments"
    }
  },
  {
    "componentId": "tab.payments.orders",
    "meta": {
      "label": "Orders",
      "order": 3,
      "parentId": "nav.payments"
    }
  },
  {
    "componentId": "tab.payments.subscriptions",
    "meta": {
      "label": "Subscriptions",
      "order": 4,
      "parentId": "nav.payments"
    }
  },
  {
    "componentId": "tab.payments.links",
    "meta": {
      "label": "Payment Links",
      "order": 5,
      "parentId": "nav.payments"
    }
  },
  {
    "componentId": "tab.payments.transactions",
    "meta": {
      "label": "Transactions",
      "order": 6,
      "parentId": "nav.payments"
    }
  },
  {
    "componentId": "tab.payments.products",
    "meta": {
      "label": "Products",
      "order": 7,
      "parentId": "nav.payments",
      "badgeText": "New"
    }
  },
  {
    "componentId": "tab.payments.coupons",
    "meta": {
      "label": "Coupons",
      "order": 8,
      "parentId": "nav.payments"
    }
  },
  {
    "componentId": "tab.payments.settings",
    "meta": {
      "label": "Settings",
      "order": 9,
      "parentId": "nav.payments"
    }
  },
  {
    "componentId": "tab.payments.integrations",
    "meta": {
      "label": "Integrations",
      "order": 10,
      "parentId": "nav.payments"
    }
  }
]
```

---

## 🚨 Common Migration Issues

### 1. Nested Children (3+ Levels)

Your navigation has deeply nested structures. The migration handles this recursively!

```typescript
// Old structure
{
  name: "Invoices",
  children: [
    {
      name: "All Invoices",
      items: [  // Another level!
        { name: "Invoice Settings" }
      ]
    }
  ]
}

// Migrated structure
nav.payments.invoices (parent)
  ├── nav.payments.invoices.all-invoices (child)
  │   └── nav.payments.invoices.settings (grandchild)
```

### 2. Dividers

Dividers are registered as components too:

```typescript
{
  componentId: "divider.payments-divider-1",
  componentType: "divider",
  meta: { order: 5.5 }  // Between items
}
```

Handle on frontend:

```typescript
if (item.componentType === 'divider') {
  return <hr className="nav-divider" />
}
```

### 3. Conditional Visibility (Feature Flags)

Items with `labs: true` or company-specific visibility:

```typescript
// Backend stores the flags
{
  meta: {
    labs: true,
    hideForCompanyId: "company_123",
    showOnlyForCompanyId: "company_456"
  }
}

// Frontend checks these flags
const shouldShow = (item) => {
  if (item.meta.labs && !user.labsEnabled) return false
  if (item.meta.hideForCompanyId === user.companyId) return false
  if (item.meta.showOnlyForCompanyId &&
      item.meta.showOnlyForCompanyId !== user.companyId) return false
  return true
}
```

---

## 📦 Migration Scripts Reference

### Files Created

```
apps/feature-permissions/src/rbac/migration/
├── legacy-permission-mapping.ts      # Permission conversion maps
├── migrate-navigation.ts             # Core migration logic
├── migrate-from-json.ts              # CLI to migrate from JSON files
└── run-navigation-migration.ts       # CLI for manual migration
```

### Run Commands

```bash
# From JSON files (recommended)
npx ts-node apps/feature-permissions/src/rbac/migration/migrate-from-json.ts

# With custom file paths
npx ts-node apps/feature-permissions/src/rbac/migration/migrate-from-json.ts \
  /path/to/location-nav.json \
  /path/to/agency-nav.json

# Make script executable (optional)
chmod +x apps/feature-permissions/src/rbac/migration/migrate-from-json.ts
./apps/feature-permissions/src/rbac/migration/migrate-from-json.ts
```

---

## ✅ Post-Migration Checklist

- [ ] Run migration script successfully
- [ ] Verify all components registered (check count)
- [ ] Test navigation API endpoints
- [ ] Check permission filtering works
- [ ] Verify ordering is correct
- [ ] Test nested navigation (children, grandchildren)
- [ ] Check badges and icons are preserved
- [ ] Test visibility toggling
- [ ] Test order updating
- [ ] Update frontend to use new endpoints
- [ ] Test with different user permissions
- [ ] Monitor performance (should be fast with caching)
- [ ] Set up navigation caching on frontend
- [ ] Remove old hardcoded navigation (gradual)
- [ ] Document custom components for team

---

## 🎉 Benefits After Migration

✅ **Dynamic Control** - Change navigation without code deployment
✅ **Permission-Based** - Users only see what they can access
✅ **Easy Ordering** - Drag-and-drop reordering via admin panel
✅ **Tenant Customization** - Different nav per location/organization
✅ **Feature Flags** - Easy beta testing and gradual rollouts
✅ **Centralized Management** - One place to manage all UI components
✅ **Performance** - Cached navigation, bulk permission checks
✅ **Maintainability** - No more 14K line navigation files!

---

## 📞 Need Help?

### Documentation

- **Migration Guide:** This file
- **Dynamic UI Guide:** `DYNAMIC_UI_COMPONENTS.md`
- **Implementation Guide:** `IMPLEMENTATION_GUIDE.md`
- **Quick Start:** `QUICK_START_GUIDE.md`

### Debugging

```bash
# Check migration logs
tail -f logs/migration.log

# Test specific component
curl "https://dev.leadconnectorhq.com/rbac/components?moduleId=payments&featureId=invoices"

# Check component detail
curl https://dev.leadconnectorhq.com/rbac/components | jq '.[] | select(.componentId == "tab.payments.invoices")'
```

---

**Good luck with your migration!** 🚀

Once migrated, your navigation will be fully dynamic, permission-controlled, and easily manageable!
