# 📱 Dynamic UI Components

**Last Updated:** October 13, 2025
**Owner:** Daljeet Singh
**Status:** 🟢 Complete

---

## Overview

The Dynamic UI Components system provides database-driven, permission-controlled rendering of navigation items, tabs, buttons, and other UI elements. This eliminates hardcoded UI configuration and enables flexible, role-based interface customization.

### Benefits

- ✅ **No Hardcoded Config** - UI structure stored in database, not code
- ✅ **Permission-Controlled** - Show/hide based on user permissions
- ✅ **Multi-Tenant** - Different UI for different tenants
- ✅ **Easy Updates** - Change navigation without code deployment
- ✅ **Performance** - Bulk permission checks minimize API calls

---

## Component Types

### Navigation Components

**Format:** `nav.{module}.{feature}`

Main navigation items in the sidebar.

```typescript
{
  "componentId": "nav.payments-core.payments",
  "componentType": "nav",
  "moduleId": "payments-core",
  "featureId": "payments",
  "permissions": {
    "all": ["category:payments.module:payments-core.feature:payments.permission:view"]
  },
  "meta": {
    "label": "Payments",
    "icon": "credit-card",
    "route": "/payments",
    "order": 10
  },
  "isActive": true
}
```

### Tab Components

**Format:** `tab.{module}.{feature}`

Sub-navigation tabs under main navigation items.

```typescript
{
  "componentId": "tab.invoice.invoice",
  "componentType": "tab",
  "moduleId": "invoice",
  "featureId": "invoice",
  "permissions": {
    "any": ["category:payments.module:invoice.feature:invoice.permission:view"]
  },
  "meta": {
    "label": "Invoices & Estimates",
    "route": "/payments/invoices",
    "parentNav": "nav.payments-core.payments",
    "order": 1
  },
  "isActive": true
}
```

### Button Components

**Format:** `btn.{module}.{feature}.{action}`

Action buttons within pages.

```typescript
{
  "componentId": "btn.invoice.invoice.create",
  "componentType": "button",
  "moduleId": "invoice",
  "featureId": "invoice",
  "permissions": {
    "any": [
      "category:payments.module:invoice.feature:invoice.permission:create",
      "category:payments.module:invoice.feature:invoice.permission:manage"
    ]
  },
  "meta": {
    "label": "Create Invoice",
    "action": "create",
    "variant": "primary"
  },
  "isActive": true
}
```

### Page Components

**Format:** `page.{module}.{feature}[.{page-type}]`

Full pages or views.

```typescript
{
  "componentId": "page.invoice.invoice.list",
  "componentType": "page",
  "moduleId": "invoice",
  "featureId": "invoice",
  "permissions": {
    "all": ["category:payments.module:invoice.feature:invoice.permission:view"]
  },
  "meta": {
    "title": "Invoices",
    "route": "/payments/invoices",
    "breadcrumb": "Payments > Invoices"
  },
  "isActive": true
}
```

### Form Components

**Format:** `form.{module}.{feature}.{name}`

Forms and form fields.

```typescript
{
  "componentId": "form.invoice.invoice.create",
  "componentType": "form",
  "moduleId": "invoice",
  "featureId": "invoice",
  "permissions": {
    "all": ["category:payments.module:invoice.feature:invoice.permission:create"]
  },
  "meta": {
    "title": "Create New Invoice",
    "fields": ["customer", "amount", "dueDate"]
  },
  "isActive": true
}
```

---

## Registering Components

### API Endpoint

```
POST /rbac/components
PUT /rbac/components/{componentId}
```

### Example: Register Navigation Item

```bash
curl -X POST https://dev.leadconnectorhq.com/rbac/components \
  -H "Content-Type: application/json" \
  -d '{
    "componentId": "nav.payments-core.payments",
    "componentType": "nav",
    "moduleId": "payments-core",
    "featureId": "payments",
    "permissions": {
      "all": ["category:payments.module:payments-core.feature:payments.permission:view"]
    },
    "meta": {
      "label": "Payments",
      "icon": "credit-card",
      "route": "/payments",
      "order": 10
    },
    "isActive": true
  }'
```

### Code Example: Batch Registration

```typescript
import { RbacService } from './rbac/rbac.service';

@Injectable()
export class ComponentRegistrationService {
  constructor(private rbacService: RbacService) {}

  async registerPaymentsComponents() {
    const components = [
      {
        componentId: 'nav.payments-core.payments',
        componentType: 'nav',
        moduleId: 'payments-core',
        featureId: 'payments',
        permissions: {
          all: ['category:payments.module:payments-core.feature:payments.permission:view'],
        },
        meta: {
          label: 'Payments',
          icon: 'credit-card',
          route: '/payments',
          order: 10,
        },
        isActive: true,
      },
      {
        componentId: 'tab.invoice.invoice',
        componentType: 'tab',
        moduleId: 'invoice',
        featureId: 'invoice',
        permissions: {
          any: ['category:payments.module:invoice.feature:invoice.permission:view'],
        },
        meta: {
          label: 'Invoices & Estimates',
          route: '/payments/invoices',
          parentNav: 'nav.payments-core.payments',
          order: 1,
        },
        isActive: true,
      },
      {
        componentId: 'btn.invoice.invoice.create',
        componentType: 'button',
        moduleId: 'invoice',
        featureId: 'invoice',
        permissions: {
          any: ['category:payments.module:invoice.feature:invoice.permission:create'],
        },
        meta: {
          label: 'Create Invoice',
          action: 'create',
        },
        isActive: true,
      },
    ];

    for (const component of components) {
      await this.rbacService.upsertComponentPermission(component);
      console.log(`Registered component: ${component.componentId}`);
    }
  }
}
```

---

## Retrieving Components

### Get All Components

```bash
GET /rbac/components
```

### Filter by Module

```bash
GET /rbac/components?moduleId=invoice&featureId=invoice
```

### Filter by Type

```bash
GET /rbac/components?componentType=nav
```

### Get Navigation Hierarchy

```bash
GET /rbac/components/navigation
```

**Response:**

```json
{
  "navigation": [
    {
      "componentId": "nav.payments-core.payments",
      "label": "Payments",
      "icon": "credit-card",
      "route": "/payments",
      "order": 10,
      "tabs": [
        {
          "componentId": "tab.invoice.invoice",
          "label": "Invoices & Estimates",
          "route": "/payments/invoices",
          "order": 1
        },
        {
          "componentId": "tab.payments-core.orders",
          "label": "Orders",
          "route": "/payments/orders",
          "order": 2
        }
      ]
    }
  ]
}
```

---

## Vue 3 Integration

### Dynamic Navigation Component

```vue
<!-- components/DynamicNavigation.vue -->
<script setup lang="ts">
import { ref, onMounted } from 'vue';
import { useAuthStore } from '@/stores/auth';
import { usePermissions } from '@/composables/usePermissions';
import axios from 'axios';

interface TabItem {
  componentId: string;
  label: string;
  route: string;
  order: number;
  icon?: string;
}

interface NavItem {
  componentId: string;
  label: string;
  icon: string;
  route: string;
  order: number;
  tabs?: TabItem[];
}

const authStore = useAuthStore();
const { checkBulkAccess } = usePermissions();
const navItems = ref<NavItem[]>([]);
const loading = ref(true);
const expandedNav = ref<Set<string>>(new Set());

onMounted(async () => {
  await loadNavigation();
});

const loadNavigation = async () => {
  if (!authStore.user) return;

  try {
    // 1. Fetch all navigation components
    const { data: navData } = await axios.get('/rbac/components/navigation');

    // 2. Extract all component IDs
    const componentIds: string[] = [];
    navData.navigation.forEach((nav: NavItem) => {
      componentIds.push(nav.componentId);
      nav.tabs?.forEach((tab) => componentIds.push(tab.componentId));
    });

    // 3. Bulk permission check
    const permissions = await checkBulkAccess(componentIds);

    // 4. Filter allowed items
    const allowedNavItems = navData.navigation
      .filter((nav: NavItem) => permissions[nav.componentId]?.allow)
      .map((nav: NavItem) => ({
        ...nav,
        tabs: nav.tabs
          ?.filter((tab) => permissions[tab.componentId]?.allow)
          .sort((a, b) => a.order - b.order),
      }))
      .sort((a, b) => a.order - b.order);

    navItems.value = allowedNavItems;
  } catch (error) {
    console.error('Failed to load navigation', error);
  } finally {
    loading.value = false;
  }
};

const toggleNav = (componentId: string) => {
  if (expandedNav.value.has(componentId)) {
    expandedNav.value.delete(componentId);
  } else {
    expandedNav.value.add(componentId);
  }
};

const isExpanded = (componentId: string) => {
  return expandedNav.value.has(componentId);
};
</script>

<template>
  <nav class="sidebar">
    <div v-if="loading" class="sidebar-loading">Loading navigation...</div>

    <div v-else>
      <div
        v-for="item in navItems"
        :key="item.componentId"
        class="nav-item"
      >
        <RouterLink
          :to="item.route"
          class="nav-link"
          @click="item.tabs && item.tabs.length > 0 && toggleNav(item.componentId)"
        >
          <i :class="`icon-${item.icon}`" />
          <span>{{ item.label }}</span>
          <i
            v-if="item.tabs && item.tabs.length > 0"
            :class="[
              'icon-chevron',
              isExpanded(item.componentId) ? 'icon-chevron-down' : 'icon-chevron-right'
            ]"
          />
        </RouterLink>

        <div
          v-if="item.tabs && item.tabs.length > 0 && isExpanded(item.componentId)"
          class="tabs"
        >
          <RouterLink
            v-for="tab in item.tabs"
            :key="tab.componentId"
            :to="tab.route"
            class="tab-link"
          >
            <i v-if="tab.icon" :class="`icon-${tab.icon}`" />
            {{ tab.label }}
          </RouterLink>
        </div>
      </div>
    </div>
  </nav>
</template>

<style scoped>
.sidebar {
  width: 250px;
  background-color: #1f2937;
  color: white;
  padding: 1rem;
}

.sidebar-loading {
  text-align: center;
  padding: 2rem;
  color: #9ca3af;
}

.nav-item {
  margin-bottom: 0.5rem;
}

.nav-link {
  display: flex;
  align-items: center;
  padding: 0.75rem 1rem;
  border-radius: 0.375rem;
  text-decoration: none;
  color: #d1d5db;
  transition: all 0.2s;
}

.nav-link:hover {
  background-color: #374151;
  color: white;
}

.nav-link.router-link-active {
  background-color: #3b82f6;
  color: white;
}

.nav-link i {
  margin-right: 0.75rem;
}

.icon-chevron {
  margin-left: auto;
  transition: transform 0.2s;
}

.tabs {
  margin-left: 2rem;
  margin-top: 0.25rem;
}

.tab-link {
  display: flex;
  align-items: center;
  padding: 0.5rem 1rem;
  border-radius: 0.375rem;
  text-decoration: none;
  color: #9ca3af;
  font-size: 0.875rem;
  transition: all 0.2s;
}

.tab-link:hover {
  background-color: #374151;
  color: white;
}

.tab-link.router-link-active {
  color: #60a5fa;
}

.tab-link i {
  margin-right: 0.5rem;
}
</style>
```

### Permission-Controlled Button

```vue
<!-- components/PermissionButton.vue -->
<script setup lang="ts">
import { useHasPermission } from '@/composables/usePermissions';

interface Props {
  componentId: string;
  label: string;
  variant?: 'primary' | 'secondary' | 'danger';
  disabled?: boolean;
}

const props = withDefaults(defineProps<Props>(), {
  variant: 'primary',
  disabled: false,
});

const emit = defineEmits<{
  click: [];
}>();

const { hasPermission } = useHasPermission(props.componentId);

const handleClick = () => {
  if (!props.disabled) {
    emit('click');
  }
};
</script>

<template>
  <button
    v-if="hasPermission"
    :class="['btn', `btn-${variant}`, { 'btn-disabled': disabled }]"
    :disabled="disabled"
    @click="handleClick"
  >
    {{ label }}
  </button>
</template>

<style scoped>
.btn {
  padding: 0.5rem 1rem;
  border-radius: 0.375rem;
  font-weight: 500;
  cursor: pointer;
  transition: all 0.2s;
}

.btn-primary {
  background-color: #3b82f6;
  color: white;
}

.btn-primary:hover:not(.btn-disabled) {
  background-color: #2563eb;
}

.btn-secondary {
  background-color: #6b7280;
  color: white;
}

.btn-danger {
  background-color: #ef4444;
  color: white;
}

.btn-disabled {
  opacity: 0.5;
  cursor: not-allowed;
}
</style>
```

**Usage:**

```vue
<PermissionButton
  component-id="btn.invoice.invoice.create"
  label="Create Invoice"
  variant="primary"
  @click="handleCreate"
/>
```

### Permission Directive

```typescript
// directives/permission.ts
import { Directive } from 'vue';
import { usePermissions } from '@/composables/usePermissions';

export const vPermission: Directive = {
  async mounted(el, binding) {
    const { checkAccess } = usePermissions();
    const componentId = binding.value;

    if (!componentId) {
      console.warn('v-permission: No component ID provided');
      return;
    }

    const hasPermission = await checkAccess(componentId);

    if (!hasPermission) {
      el.style.display = 'none';
    }
  },
};
```

**Usage:**

```vue
<button v-permission="'btn.invoice.invoice.create'" @click="handleCreate">
  Create Invoice
</button>
```

---

## Migration from Hardcoded Navigation

### Before: Hardcoded Config (14,000 lines)

```typescript
// ❌ Old approach: navigation-config.ts
export const NAVIGATION_CONFIG = {
  payments: {
    label: 'Payments',
    icon: 'credit-card',
    route: '/payments',
    visible: (user) => user.hasPermission('payments_view'),
    tabs: [
      {
        label: 'Invoices',
        route: '/payments/invoices',
        visible: (user) => user.hasPermission('invoices_view'),
      },
      {
        label: 'Orders',
        route: '/payments/orders',
        visible: (user) => user.hasPermission('orders_view'),
      },
      // ... 200+ more hardcoded items
    ],
  },
  // ... 50+ more modules
};
```

### After: Database-Driven

```vue
<!-- ✅ New approach: Dynamic loading -->
<script setup lang="ts">
import { ref, onMounted } from 'vue';
import { useNavigationStore } from '@/stores/navigation';

const navigationStore = useNavigationStore();

onMounted(async () => {
  // Load from API, automatically filtered by permissions
  await navigationStore.loadNavigation();
});
</script>

<template>
  <nav>
    <div
      v-for="item in navigationStore.navItems"
      :key="item.componentId"
    >
      <NavItem :item="item" />
    </div>
  </nav>
</template>
```

**Benefits:**
- ✅ No more code deployments for navigation changes
- ✅ Automatic permission filtering
- ✅ Multi-tenant customization
- ✅ A/B testing capability
- ✅ Easy rollback

---

## Performance Optimization

### 1. Bulk Permission Checks

**Bad:** Individual checks (N requests)

```typescript
// ❌ Slow: 50 requests for 50 components
for (const component of components) {
  const hasAccess = await checkAccess(component.componentId);
  if (hasAccess) {
    visibleComponents.push(component);
  }
}
```

**Good:** Bulk check (1 request)

```typescript
// ✅ Fast: 1 request for 50 components
const componentIds = components.map((c) => c.componentId);
const permissions = await checkBulkAccess(componentIds);
const visibleComponents = components.filter(
  (c) => permissions[c.componentId]?.allow
);
```

### 2. Client-Side Caching

```typescript
// composables/usePermissions.ts
const permissionCache = ref<Record<string, PermissionResult>>({});
const CACHE_TTL = 5 * 60 * 1000; // 5 minutes

function getCachedPermission(componentId: string): PermissionResult | null {
  const cached = permissionCache.value[componentId];
  const timestamp = cacheTimestamps.get(componentId);
  
  if (!cached || !timestamp) return null;
  
  const age = Date.now() - timestamp;
  if (age > CACHE_TTL) {
    delete permissionCache.value[componentId];
    cacheTimestamps.delete(componentId);
    return null;
  }
  
  return cached;
}
```

### 3. Server-Side Caching

Components are cached in Redis with 60-minute TTL:

```
GET /rbac/components?moduleId=invoice
→ Cache key: components:invoice
→ TTL: 60 minutes
→ Latency: ~2ms (cache hit)
```

### 4. Lazy Loading

```vue
<script setup lang="ts">
import { ref, onMounted } from 'vue';

// Load navigation immediately (above fold)
onMounted(async () => {
  await loadMainNavigation();
});

// Load tabs on demand (when user expands nav item)
function onNavExpand(navItemId: string) {
  loadTabsForNav(navItemId);
}
</script>
```

---

## Component Lifecycle

### 1. Registration (Setup Phase)

```typescript
// During application bootstrap or migration
await componentService.upsertComponent({
  componentId: 'nav.payments-core.payments',
  componentType: 'nav',
  // ...
});
```

### 2. Retrieval (Runtime)

```typescript
// On user login or page load
const navigation = await componentService.getNavigation(userId, scopeChain);
```

### 3. Permission Check (Runtime)

```typescript
// Automatic filtering during retrieval
const authorizedComponents = await componentService.getAuthorizedComponents(
  userId,
  scopeChain,
  'nav'
);
```

### 4. Update (Maintenance)

```typescript
// Update component metadata (label, icon, route)
await componentService.updateComponent('nav.payments-core.payments', {
  meta: { label: 'Payments & Billing' },
});
```

### 5. Deactivation

```typescript
// Soft delete (hide without removing)
await componentService.deactivateComponent('nav.old-feature.removed');
```

---

## Best Practices

### 1. Component ID Naming

```typescript
// ✅ Good: Consistent, hierarchical
'nav.payments-core.payments'
'tab.invoice.invoice'
'btn.invoice.invoice.create'

// ❌ Bad: Inconsistent, ambiguous
'payments_nav'
'invoiceTab'
'createBtn'
```

### 2. Permission Rules

```typescript
// ✅ Good: Use "any" for alternative permissions
{
  permissions: {
    any: [
      'category:payments.module:invoice.feature:invoice.permission:edit',
      'category:payments.module:invoice.feature:invoice.permission:manage'
    ]
  }
}

// ✅ Good: Use "all" for required base permissions
{
  permissions: {
    all: ['category:payments.module:core.feature:payments.permission:view'],
    any: ['category:payments.module:invoice.feature:invoice.permission:create']
  }
}
```

### 3. Metadata Organization

```typescript
// ✅ Good: Structured, typed metadata
{
  meta: {
    label: 'Create Invoice',
    icon: 'plus',
    route: '/payments/invoices/create',
    order: 10,
    variant: 'primary',
    shortcut: 'Ctrl+N'
  }
}
```

### 4. Order Management

```typescript
// Use order field for deterministic sorting
const sortedComponents = components.sort((a, b) => 
  (a.meta.order || 999) - (b.meta.order || 999)
);
```

---

## Next Steps

- **Frontend Hooks:** [[Frontend Integration]] - Complete Vue 3 integration
- **Backend Setup:** [[Backend Integration]] - NestJS guards and middleware
- **Migration:** [[Navigation Migration Guide]] - Migrate hardcoded navigation
- **Examples:** [[Use Cases]] - Real-world implementation patterns

---

## 💡 Key Takeaways

> **Bulk checks are essential:** Always use bulk permission checks for UI hydration to minimize API calls.

> **Client-side caching:** Cache permission results for 5 minutes to improve perceived performance.

> **Progressive loading:** Load navigation first, tabs on demand, to optimize initial page load.

> **Database-driven flexibility:** Change navigation structure without code deployments.

---

_Last Updated: October 13, 2025_
_Maintained by: Daljeet Singh_
