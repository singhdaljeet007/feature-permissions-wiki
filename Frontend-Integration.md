# 🎨 Frontend Integration (Vue 3)

**Last Updated:** October 13, 2025
**Owner:** Daljeet Singh
**Status:** 🟢 Complete

---

## Overview

This guide covers Vue 3 frontend integration patterns for the Feature Permissions Framework, using the Composition API, composables, and permission-controlled components.

### What You'll Learn

- ✅ JWT token management (storage, refresh, expiry)
- ✅ Vue 3 composables for permissions
- ✅ Axios interceptors for auto-refresh
- ✅ Permission-controlled components
- ✅ Dynamic navigation rendering
- ✅ Error handling

---

## Table of Contents

1. [Authentication Setup](#authentication-setup)
2. [Composables](#composables)
3. [Axios Interceptors](#axios-interceptors)
4. [Permission Components](#permission-components)
5. [Dynamic Navigation](#dynamic-navigation)
6. [Best Practices](#best-practices)

---

## Authentication Setup

### Token Storage Strategy

| Storage           | Security   | Use Case                     |
| ----------------- | ---------- | ---------------------------- |
| **httpOnly Cookie** | ⭐⭐⭐⭐⭐ | Refresh tokens (recommended) |
| **Pinia Store**   | ⭐⭐⭐⭐   | Access tokens (in-memory)    |
| **localStorage**  | ⭐⭐       | Access tokens (fallback)     |

### Auth Store (Pinia)

```typescript
// stores/auth.ts
import { defineStore } from 'pinia';
import { ref, computed } from 'vue';
import axios from 'axios';

export interface User {
  id: string;
  name: string;
  email: string;
}

export interface ScopeChain {
  scopeType: 'global' | 'organization' | 'company' | 'location';
  scopeId?: string;
}

export const useAuthStore = defineStore('auth', () => {
  // State
  const user = ref<User | null>(null);
  const accessToken = ref<string | null>(null);
  const scopeChain = ref<ScopeChain[]>([]);
  const isLoading = ref(true);

  // Getters
  const isAuthenticated = computed(() => !!user.value && !!accessToken.value);

  // Actions
  async function verifyToken(token: string) {
    try {
      const { data } = await axios.post('/rbac/auth/verify', { token });
      if (data.valid) {
        user.value = {
          id: data.payload.principalId,
          name: data.payload.displayName,
          email: data.payload.email,
        };
        scopeChain.value = data.payload.scopeChain;
        return true;
      }
      return false;
    } catch (error) {
      console.error('Token verification failed', error);
      return false;
    }
  }

  async function login(userId: string, locationId: string) {
    try {
      const { data } = await axios.post('/rbac/auth/token', {
        principalType: 'user',
        principalId: userId,
        scopeChain: [
          { scopeType: 'location', scopeId: locationId },
          { scopeType: 'company', scopeId: 'comp_123' },
          { scopeType: 'global' },
        ],
      });

      accessToken.value = data.accessToken;
      localStorage.setItem('accessToken', data.accessToken);
      
      // Refresh token stored in httpOnly cookie by backend
      scopeChain.value = data.scopeChain;
      
      await verifyToken(data.accessToken);
      return true;
    } catch (error) {
      console.error('Login failed', error);
      throw error;
    }
  }

  async function logout() {
    try {
      await axios.post('/rbac/auth/revoke');
    } catch (error) {
      console.error('Logout error', error);
    }
    
    user.value = null;
    accessToken.value = null;
    scopeChain.value = [];
    localStorage.removeItem('accessToken');
  }

  async function initialize() {
    const token = localStorage.getItem('accessToken');
    if (token) {
      accessToken.value = token;
      const isValid = await verifyToken(token);
      if (!isValid) {
        await logout();
      }
    }
    isLoading.value = false;
  }

  return {
    // State
    user,
    accessToken,
    scopeChain,
    isLoading,
    // Getters
    isAuthenticated,
    // Actions
    login,
    logout,
    verifyToken,
    initialize,
  };
});
```

### Initialize Auth in App

```vue
<!-- App.vue -->
<script setup lang="ts">
import { onMounted } from 'vue';
import { useAuthStore } from './stores/auth';
import { setupAxiosInterceptors } from './utils/axiosInterceptors';

const authStore = useAuthStore();

onMounted(async () => {
  setupAxiosInterceptors();
  await authStore.initialize();
});
</script>

<template>
  <div id="app">
    <RouterView v-if="!authStore.isLoading" />
    <div v-else>Loading...</div>
  </div>
</template>
```

---

## Composables

### usePermissions Composable

```typescript
// composables/usePermissions.ts
import { ref, computed } from 'vue';
import { useAuthStore } from '@/stores/auth';
import axios from 'axios';

interface PermissionResult {
  allow: boolean;
  matched: string[];
}

// In-memory cache
const permissionCache = ref<Record<string, PermissionResult>>({});
const CACHE_TTL = 5 * 60 * 1000; // 5 minutes
const cacheTimestamps = new Map<string, number>();

export function usePermissions() {
  const authStore = useAuthStore();

  const checkBulkAccess = async (
    componentIds: string[]
  ): Promise<Record<string, PermissionResult>> => {
    if (!authStore.user) {
      return componentIds.reduce((acc, id) => {
        acc[id] = { allow: false, matched: [] };
        return acc;
      }, {} as Record<string, PermissionResult>);
    }

    // Check cache first
    const now = Date.now();
    const uncachedIds = componentIds.filter((id) => {
      const cached = permissionCache.value[id];
      const timestamp = cacheTimestamps.get(id);
      return !cached || !timestamp || now - timestamp > CACHE_TTL;
    });

    // Return cached results if all are cached
    if (uncachedIds.length === 0) {
      return componentIds.reduce((acc, id) => {
        acc[id] = permissionCache.value[id];
        return acc;
      }, {} as Record<string, PermissionResult>);
    }

    try {
      const { data } = await axios.post('/rbac/check-access/bulk', {
        principalType: 'user',
        principalId: authStore.user.id,
        scopeChain: authStore.scopeChain,
        resources: uncachedIds,
      });

      // Update cache
      Object.entries(data.results).forEach(([id, result]) => {
        permissionCache.value[id] = result as PermissionResult;
        cacheTimestamps.set(id, now);
      });

      // Return combined results
      return componentIds.reduce((acc, id) => {
        acc[id] = permissionCache.value[id];
        return acc;
      }, {} as Record<string, PermissionResult>);
    } catch (error) {
      console.error('Bulk permission check failed', error);
      return componentIds.reduce((acc, id) => {
        acc[id] = permissionCache.value[id] || { allow: false, matched: [] };
        return acc;
      }, {} as Record<string, PermissionResult>);
    }
  };

  const checkAccess = async (componentId: string): Promise<boolean> => {
    const results = await checkBulkAccess([componentId]);
    return results[componentId]?.allow || false;
  };

  const clearCache = () => {
    permissionCache.value = {};
    cacheTimestamps.clear();
  };

  return {
    checkAccess,
    checkBulkAccess,
    clearCache,
  };
}
```

### useHasPermission Composable

```typescript
// composables/useHasPermission.ts
import { ref, onMounted, watch } from 'vue';
import { usePermissions } from './usePermissions';
import { useAuthStore } from '@/stores/auth';

export function useHasPermission(componentId: string) {
  const { checkAccess } = usePermissions();
  const authStore = useAuthStore();
  const hasPermission = ref(false);
  const loading = ref(true);

  const checkPermission = async () => {
    if (!authStore.user) {
      hasPermission.value = false;
      loading.value = false;
      return;
    }

    loading.value = true;
    hasPermission.value = await checkAccess(componentId);
    loading.value = false;
  };

  onMounted(() => {
    checkPermission();
  });

  // Re-check when user changes
  watch(() => authStore.user, () => {
    checkPermission();
  });

  return {
    hasPermission,
    loading,
    checkPermission,
  };
}
```

### useHasAnyPermission Composable

```typescript
// composables/useHasAnyPermission.ts
import { ref, onMounted, watch } from 'vue';
import { usePermissions } from './usePermissions';
import { useAuthStore } from '@/stores/auth';

export function useHasAnyPermission(componentIds: string[]) {
  const { checkBulkAccess } = usePermissions();
  const authStore = useAuthStore();
  const hasAny = ref(false);
  const loading = ref(true);

  const checkPermissions = async () => {
    if (!authStore.user) {
      hasAny.value = false;
      loading.value = false;
      return;
    }

    loading.value = true;
    const results = await checkBulkAccess(componentIds);
    hasAny.value = Object.values(results).some((result) => result.allow);
    loading.value = false;
  };

  onMounted(() => {
    checkPermissions();
  });

  watch(() => authStore.user, () => {
    checkPermissions();
  });

  return {
    hasAny,
    loading,
    checkPermissions,
  };
}
```

### useHasAllPermissions Composable

```typescript
// composables/useHasAllPermissions.ts
import { ref, onMounted, watch } from 'vue';
import { usePermissions } from './usePermissions';
import { useAuthStore } from '@/stores/auth';

export function useHasAllPermissions(componentIds: string[]) {
  const { checkBulkAccess } = usePermissions();
  const authStore = useAuthStore();
  const hasAll = ref(false);
  const loading = ref(true);

  const checkPermissions = async () => {
    if (!authStore.user) {
      hasAll.value = false;
      loading.value = false;
      return;
    }

    loading.value = true;
    const results = await checkBulkAccess(componentIds);
    hasAll.value = Object.values(results).every((result) => result.allow);
    loading.value = false;
  };

  onMounted(() => {
    checkPermissions();
  });

  watch(() => authStore.user, () => {
    checkPermissions();
  });

  return {
    hasAll,
    loading,
    checkPermissions,
  };
}
```

---

## Axios Interceptors

### Token Refresh Interceptor

```typescript
// utils/axiosInterceptors.ts
import axios, { AxiosError, InternalAxiosRequestConfig } from 'axios';

let isRefreshing = false;
let failedQueue: Array<{
  resolve: (value?: any) => void;
  reject: (reason?: any) => void;
}> = [];

const processQueue = (error: AxiosError | null, token: string | null = null) => {
  failedQueue.forEach((prom) => {
    if (error) {
      prom.reject(error);
    } else {
      prom.resolve(token);
    }
  });
  failedQueue = [];
};

export function setupAxiosInterceptors() {
  // Request interceptor: Add token to headers
  axios.interceptors.request.use(
    (config) => {
      const token = localStorage.getItem('accessToken');
      if (token && config.headers) {
        config.headers.Authorization = `Bearer ${token}`;
      }
      return config;
    },
    (error) => Promise.reject(error)
  );

  // Response interceptor: Auto-refresh on 401
  axios.interceptors.response.use(
    (response) => response,
    async (error: AxiosError) => {
      const originalRequest = error.config as InternalAxiosRequestConfig & { _retry?: boolean };

      if (error.response?.status === 401 && originalRequest && !originalRequest._retry) {
        if (isRefreshing) {
          // Queue the request
          return new Promise((resolve, reject) => {
            failedQueue.push({ resolve, reject });
          })
            .then((token) => {
              if (originalRequest.headers) {
                originalRequest.headers.Authorization = `Bearer ${token}`;
              }
              return axios(originalRequest);
            })
            .catch((err) => Promise.reject(err));
        }

        originalRequest._retry = true;
        isRefreshing = true;

        try {
          // Get refresh token from cookie (sent automatically)
          const { data } = await axios.post('/rbac/auth/refresh', {}, {
            withCredentials: true // Send cookies
          });

          // Store new access token
          localStorage.setItem('accessToken', data.accessToken);
          if (axios.defaults.headers.common) {
            axios.defaults.headers.common.Authorization = `Bearer ${data.accessToken}`;
          }
          
          processQueue(null, data.accessToken);

          // Retry original request
          if (originalRequest.headers) {
            originalRequest.headers.Authorization = `Bearer ${data.accessToken}`;
          }
          return axios(originalRequest);
        } catch (err) {
          processQueue(err as AxiosError, null);
          
          // Redirect to login
          localStorage.removeItem('accessToken');
          window.location.href = '/login';
          
          return Promise.reject(err);
        } finally {
          isRefreshing = false;
        }
      }

      return Promise.reject(error);
    }
  );
}
```

---

## Permission Components

### PermissionGate Component

```vue
<!-- components/PermissionGate.vue -->
<script setup lang="ts">
import { useHasPermission } from '@/composables/useHasPermission';

interface Props {
  componentId: string;
}

const props = defineProps<Props>();
const { hasPermission, loading } = useHasPermission(props.componentId);
</script>

<template>
  <div v-if="loading">
    <slot name="loading">
      <div>Loading...</div>
    </slot>
  </div>
  
  <div v-else-if="hasPermission">
    <slot></slot>
  </div>
  
  <div v-else>
    <slot name="fallback"></slot>
  </div>
</template>
```

**Usage:**

```vue
<PermissionGate component-id="btn.invoice.invoice.create">
  <button @click="handleCreate">Create Invoice</button>
  
  <template #fallback>
    <span class="text-gray-400">No permission</span>
  </template>
  
  <template #loading>
    <div class="skeleton-loader"></div>
  </template>
</PermissionGate>
```

### PermissionButton Component

```vue
<!-- components/PermissionButton.vue -->
<script setup lang="ts">
import { useHasPermission } from '@/composables/useHasPermission';

interface Props {
  componentId: string;
  label: string;
  variant?: 'primary' | 'secondary' | 'danger';
  disabled?: boolean;
  loading?: boolean;
}

const props = withDefaults(defineProps<Props>(), {
  variant: 'primary',
  disabled: false,
  loading: false,
});

const emit = defineEmits<{
  click: [];
}>();

const { hasPermission, loading: permissionLoading } = useHasPermission(props.componentId);

const handleClick = () => {
  if (!props.disabled && !props.loading) {
    emit('click');
  }
};
</script>

<template>
  <button
    v-if="hasPermission"
    :class="[
      'btn',
      `btn-${variant}`,
      { 'btn-disabled': disabled || loading || permissionLoading }
    ]"
    :disabled="disabled || loading || permissionLoading"
    @click="handleClick"
  >
    <span v-if="loading || permissionLoading" class="spinner"></span>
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
  @click="handleCreateInvoice"
/>
```

### v-permission Custom Directive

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
      // Remove element from DOM
      el.style.display = 'none';
      // Or remove completely:
      // el.parentNode?.removeChild(el);
    }
  },
};

// Register globally in main.ts
// app.directive('permission', vPermission);
```

**Usage:**

```vue
<button v-permission="'btn.invoice.invoice.create'" @click="handleCreate">
  Create Invoice
</button>
```

---

## Dynamic Navigation

### Navigation Store

```typescript
// stores/navigation.ts
import { defineStore } from 'pinia';
import { ref } from 'vue';
import axios from 'axios';
import { usePermissions } from '@/composables/usePermissions';

export interface TabItem {
  componentId: string;
  label: string;
  route: string;
  order: number;
  icon?: string;
}

export interface NavItem {
  componentId: string;
  label: string;
  icon: string;
  route: string;
  order: number;
  tabs?: TabItem[];
}

export const useNavigationStore = defineStore('navigation', () => {
  const navItems = ref<NavItem[]>([]);
  const loading = ref(false);

  async function loadNavigation() {
    loading.value = true;
    const { checkBulkAccess } = usePermissions();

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
  }

  return {
    navItems,
    loading,
    loadNavigation,
  };
});
```

### Navigation Component

```vue
<!-- components/DynamicNavigation.vue -->
<script setup lang="ts">
import { onMounted, ref } from 'vue';
import { useNavigationStore } from '@/stores/navigation';
import { useAuthStore } from '@/stores/auth';

const navigationStore = useNavigationStore();
const authStore = useAuthStore();
const expandedNav = ref<Set<string>>(new Set());

onMounted(async () => {
  if (authStore.user) {
    await navigationStore.loadNavigation();
  }
});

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
    <div v-if="navigationStore.loading" class="sidebar-loading">
      Loading navigation...
    </div>

    <div v-else>
      <div
        v-for="item in navigationStore.navItems"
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

### Page Component with Permission Checks

```vue
<!-- views/InvoiceList.vue -->
<script setup lang="ts">
import { ref, onMounted } from 'vue';
import { useHasPermission, useHasAnyPermission } from '@/composables/usePermissions';
import PermissionButton from '@/components/PermissionButton.vue';
import PermissionGate from '@/components/PermissionGate.vue';

const invoices = ref([]);
const { hasPermission: canView } = useHasPermission(
  'category:payments.module:invoice.feature:invoice.permission:view'
);
const { hasAny: canManage } = useHasAnyPermission([
  'category:payments.module:invoice.feature:invoice.permission:edit',
  'category:payments.module:invoice.feature:invoice.permission:manage',
]);

onMounted(async () => {
  if (canView.value) {
    // Load invoices
  }
});

const handleCreateInvoice = () => {
  console.log('Create invoice');
};

const handleEditInvoice = (id: string) => {
  console.log('Edit invoice:', id);
};

const handleDeleteInvoice = (id: string) => {
  console.log('Delete invoice:', id);
};
</script>

<template>
  <div class="invoice-list">
    <PermissionGate component-id="category:payments.module:invoice.feature:invoice.permission:view">
      <div class="page-header">
        <h1>Invoices</h1>
        
        <PermissionButton
          component-id="btn.invoice.invoice.create"
          label="Create Invoice"
          variant="primary"
          @click="handleCreateInvoice"
        />
      </div>

      <table class="invoice-table">
        <thead>
          <tr>
            <th>Number</th>
            <th>Customer</th>
            <th>Amount</th>
            <th>Status</th>
            <th>Actions</th>
          </tr>
        </thead>
        <tbody>
          <tr v-for="invoice in invoices" :key="invoice.id">
            <td>{{ invoice.number }}</td>
            <td>{{ invoice.customer }}</td>
            <td>{{ invoice.amount }}</td>
            <td>{{ invoice.status }}</td>
            <td>
              <div class="actions">
                <PermissionButton
                  component-id="btn.invoice.invoice.edit"
                  label="Edit"
                  variant="secondary"
                  @click="handleEditInvoice(invoice.id)"
                />
                
                <PermissionButton
                  component-id="btn.invoice.invoice.delete"
                  label="Delete"
                  variant="danger"
                  @click="handleDeleteInvoice(invoice.id)"
                />
              </div>
            </td>
          </tr>
        </tbody>
      </table>

      <template #fallback>
        <div class="access-denied">
          <h2>Access Denied</h2>
          <p>You don't have permission to view invoices.</p>
        </div>
      </template>
    </PermissionGate>
  </div>
</template>

<style scoped>
.invoice-list {
  padding: 2rem;
}

.page-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 2rem;
}

.invoice-table {
  width: 100%;
  border-collapse: collapse;
}

.invoice-table th,
.invoice-table td {
  padding: 1rem;
  text-align: left;
  border-bottom: 1px solid #e5e7eb;
}

.actions {
  display: flex;
  gap: 0.5rem;
}

.access-denied {
  text-align: center;
  padding: 4rem;
}
</style>
```

---

## Best Practices

### 1. Bulk Checks for Performance

```vue
<script setup lang="ts">
import { ref, onMounted } from 'vue';
import { usePermissions } from '@/composables/usePermissions';

const { checkBulkAccess } = usePermissions();
const permissions = ref({});

onMounted(async () => {
  // ✅ Good: Single bulk request
  const componentIds = [
    'btn.invoice.invoice.create',
    'btn.invoice.invoice.edit',
    'btn.invoice.invoice.delete',
  ];
  
  permissions.value = await checkBulkAccess(componentIds);
});

// ❌ Bad: Multiple individual requests
// componentIds.forEach(async (id) => {
//   permissions.value[id] = await checkAccess(id);
// });
</script>
```

### 2. Cache Permission Results

The `usePermissions` composable automatically caches results for 5 minutes.

### 3. Handle Loading States

```vue
<template>
  <PermissionGate component-id="btn.create">
    <button>Create</button>
    
    <template #loading>
      <div class="skeleton-button"></div>
    </template>
  </PermissionGate>
</template>
```

### 4. Centralize Permission IDs

```typescript
// constants/permissions.ts
export const PERMISSIONS = {
  INVOICE: {
    VIEW: 'category:payments.module:invoice.feature:invoice.permission:view',
    CREATE: 'category:payments.module:invoice.feature:invoice.permission:create',
    EDIT: 'category:payments.module:invoice.feature:invoice.permission:edit',
    DELETE: 'category:payments.module:invoice.feature:invoice.permission:delete',
  },
  CONTACT: {
    VIEW: 'category:crm.module:core.feature:contacts.permission:view',
    CREATE: 'category:crm.module:core.feature:contacts.permission:create',
  },
} as const;

// Usage
<PermissionButton
  :component-id="PERMISSIONS.INVOICE.CREATE"
  label="Create Invoice"
/>
```

---

## Next Steps

- **Backend Guards:** [[Backend Integration]] - NestJS guards and decorators
- **UI Components:** [[Dynamic UI Components]] - Navigation rendering
- **Examples:** [[Use Cases]] - Real-world patterns
- **Troubleshooting:** [[Troubleshooting]] - Common issues

---

## 💡 Key Takeaways

> **Use composables:** Leverage Vue 3 Composition API for reusable permission logic.

> **Bulk checks are essential:** Always use bulk permission checks for UI hydration to minimize API calls.

> **Cache aggressively:** Built-in caching reduces API calls and improves performance.

> **Handle errors gracefully:** Default to denying access if permission checks fail.

> **Auto-refresh tokens:** Axios interceptors provide seamless token refresh.

---

_Last Updated: October 13, 2025_
_Maintained by: Daljeet Singh_
