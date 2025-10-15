# 📘 Quick Reference & Cheat Sheet

**Last Updated:** October 10, 2025
**Owner:** Daljeet Singh
**Status:** 🟢 Complete

---

## Permission Token Format

```
category:{categoryId}.module:{moduleId}.feature:{featureId}.permission:{access}
```

**Example:**

```
category:payments.module:invoice.feature:invoice.permission:view
```

---

## Component ID Format

| Type           | Format                            | Example                       |
| -------------- | --------------------------------- | ----------------------------- |
| **Navigation** | `nav.{module}.{feature}`          | `nav.payments-core.payments`  |
| **Tab**        | `tab.{module}.{feature}`          | `tab.invoice.invoice`         |
| **Button**     | `btn.{module}.{feature}.{action}` | `btn.invoice.invoice.create`  |
| **Page**       | `page.{module}.{feature}`         | `page.invoice.invoice.list`   |
| **Form**       | `form.{module}.{feature}.{name}`  | `form.invoice.invoice.create` |

---

## Common Commands

### Generate JWT Token

```bash
curl -X POST https://dev.leadconnectorhq.com/rbac/auth/token \
  -H "Content-Type: application/json" \
  -d '{
    "principalType": "user",
    "principalId": "usr_123",
    "scopeChain": [{"scopeType": "global"}]
  }'
```

### Create Role

```bash
curl -X POST https://dev.leadconnectorhq.com/rbac/roles \
  -H "Content-Type: application/json" \
  -d '{
    "roleId": "my-role",
    "name": "My Role",
    "bindings": ["category:crm.module:core.feature:contacts.permission:view"]
  }'
```

### Grant Role

```bash
curl -X POST https://dev.leadconnectorhq.com/rbac/roles/grant \
  -H "Content-Type: application/json" \
  -d '{
    "principalType": "user",
    "principalId": "usr_123",
    "scopeType": "global",
    "roleId": "my-role"
  }'
```

### Check Permission

```bash
curl -X POST https://dev.leadconnectorhq.com/rbac/check-access \
  -H "Content-Type: application/json" \
  -d '{
    "principalType": "user",
    "principalId": "usr_123",
    "scopeChain": [{"scopeType": "global"}],
    "resource": "category:crm.module:core.feature:contacts.permission:view"
  }'
```

### Get Navigation

```bash
curl "https://dev.leadconnectorhq.com/rbac/ui/navigation?principalType=user&principalId=usr_123&scopeChain=%5B%7B%22scopeType%22%3A%22global%22%7D%5D&scope=location"
```

### Get Tabs

```bash
curl "https://dev.leadconnectorhq.com/rbac/ui/tabs?parentId=nav.payments-core.payments&principalType=user&principalId=usr_123&scopeChain=%5B%7B%22scopeType%22%3A%22global%22%7D%5D"
```

---

## Access Levels

| Level     | Use Case                         |
| --------- | -------------------------------- |
| `view`    | Read-only access                 |
| `create`  | Create new items                 |
| `edit`    | Modify existing items            |
| `delete`  | Remove items                     |
| `manage`  | Full CRUD (create, edit, delete) |
| `admin`   | Full administrative access       |
| `publish` | Publish/deploy actions           |
| `execute` | Execute bulk operations          |

---

## Scope Chain

```
Global (Platform-wide)
  └── Organization (Multi-company)
      └── Company (Agency/Business)
          └── Location (Sub-account)
```

**Format:**

```json
[
  { "scopeType": "location", "scopeId": "loc_123" },
  { "scopeType": "company", "scopeId": "comp_456" },
  { "scopeType": "global" }
]
```

---

## Principal Types

| Type             | Use Case                       |
| ---------------- | ------------------------------ |
| `user`           | Human users                    |
| `apiKey`         | Service accounts, integrations |
| `serviceAccount` | Internal microservices         |

---

## Common Permission Patterns

### Payments

```
category:payments.module:invoice.feature:invoice.permission:view
category:payments.module:invoice.feature:invoice.permission:create
category:payments.module:payments-core.feature:orders.permission:view
category:payments.module:payments-core.feature:subscriptions.permission:manage
```

### CRM

```
category:crm.module:core.feature:contacts.permission:view
category:crm.module:core.feature:contacts.permission:create
category:crm.module:core.feature:opportunities.permission:manage
```

### Automation

```
category:automation.module:workflows.feature:workflows.permission:view
category:automation.module:workflows.feature:workflows.permission:publish
category:automation.module:campaigns.feature:campaigns.permission:manage
```

### Marketing

```
category:marketing.module:email.feature:email.permission:view
category:marketing.module:email.feature:email.permission:send
category:marketing.module:social.feature:social.permission:publish
```

---

## Frontend Integration

### React Hook - usePermission

```typescript
import { usePermission } from '@/hooks/usePermission'

function InvoiceButton() {
  const { hasPermission } = usePermission()
  const canCreate = hasPermission(
    'category:payments.module:invoice.feature:invoice.permission:create',
  )

  if (!canCreate) return null

  return <button>Create Invoice</button>
}
```

### React Hook - useNavigation

```typescript
import { useNavigation } from '@/hooks/useNavigation'

function Sidebar() {
  const { navigation, loading } = useNavigation('location')

  if (loading) return <Spinner />

  return (
    <nav>
      {navigation.map((item) => (
        <NavItem key={item.componentId} item={item} />
      ))}
    </nav>
  )
}
```

### Axios Interceptor

```typescript
import axios from 'axios'

// Add token to requests
axios.interceptors.request.use((config) => {
  const token = localStorage.getItem('accessToken')
  if (token) {
    config.headers.Authorization = `Bearer ${token}`
  }
  return config
})

// Auto-refresh on 401
axios.interceptors.response.use(
  (response) => response,
  async (error) => {
    if (error.response?.status === 401) {
      const refreshToken = localStorage.getItem('refreshToken')
      const { data } = await axios.post('/rbac/auth/refresh', { refreshToken })
      localStorage.setItem('accessToken', data.accessToken)
      error.config.headers.Authorization = `Bearer ${data.accessToken}`
      return axios(error.config)
    }
    return Promise.reject(error)
  },
)
```

---

## Backend Protection

### NestJS Decorator

```typescript
import { UseGuards } from '@nestjs/common'
import { RequirePermissions } from '@/rbac/decorators'
import { RbacGuard } from '@/rbac/guards'

@Controller('invoices')
@UseGuards(RbacGuard)
export class InvoicesController {
  @Post()
  @RequirePermissions(
    'category:payments.module:invoice.feature:invoice.permission:create',
  )
  async createInvoice(@Body() dto: CreateInvoiceDto) {
    return this.invoicesService.create(dto)
  }

  @Get()
  @RequirePermissions(
    'category:payments.module:invoice.feature:invoice.permission:view',
  )
  async listInvoices() {
    return this.invoicesService.findAll()
  }
}
```

---

## Migration Commands

### Export Navigation

```bash
cd apps/feature-permissions/documentation/examples
node export-navigation-helper.js
```

### Run Migration

```bash
npx ts-node apps/feature-permissions/src/rbac/migration/migrate-from-json.ts
```

### Verify Migration

```bash
# Check component count
curl https://dev.leadconnectorhq.com/rbac/components | jq 'length'

# List all components
curl https://dev.leadconnectorhq.com/rbac/components | jq '.[].componentId'

# Filter by type
curl "https://dev.leadconnectorhq.com/rbac/components?type=nav" | jq '.[].componentId'
```

---

## Environment Variables

```bash
# JWT Secrets
JWT_ACCESS_SECRET=your_access_secret_here
JWT_REFRESH_SECRET=your_refresh_secret_here

# Token Expiry
JWT_ACCESS_EXPIRY=30m
JWT_REFRESH_EXPIRY=30d

# Redis
REDIS_URL=redis://localhost:6379
REDIS_CACHE_TTL=900

# Firestore
FIRESTORE_PROJECT_ID=your_project_id
FIRESTORE_COLLECTION=rbac_permissions
```

---

## Troubleshooting

### Token Expired

```bash
# Use refresh token
curl -X POST https://dev.leadconnectorhq.com/rbac/auth/refresh \
  -d '{"refreshToken": "your_refresh_token"}'
```

### Permission Denied

```bash
# Check user's permissions
curl "https://dev.leadconnectorhq.com/rbac/permissions/usr_123?principalType=user&scopeType=global"

# Check user's roles
curl "https://dev.leadconnectorhq.com/rbac/users/usr_123/roles?scopeType=global"
```

### Component Not Showing

```bash
# Verify component exists
curl https://dev.leadconnectorhq.com/rbac/components | jq '.[] | select(.componentId == "nav.payments-core.payments")'

# Check permissions
curl -X POST https://dev.leadconnectorhq.com/rbac/check-access \
  -d '{
    "principalType": "user",
    "principalId": "usr_123",
    "scopeChain": [{"scopeType": "global"}],
    "resource": "category:payments.module:payments-core.feature:payments-core.permission:view"
  }'
```

### Clear Cache

```bash
# Clear Redis cache
redis-cli FLUSHDB
```

---

## Quick Links

- **Postman Collection:** `apps/feature-permissions/documentation/examples/postman-collection.json`
- **Permission Tokens:** `apps/feature-permissions/documentation/permissionTokens.json`
- **Migration Scripts:** `apps/feature-permissions/src/rbac/migration/`
- **Full Docs:** `apps/feature-permissions/documentation/README.md`

---

## Performance Tips

1. **Use Bulk Operations:** Check multiple permissions at once
2. **Cache Tokens:** Store JWT in httpOnly cookies
3. **Lazy Load Navigation:** Fetch on demand, not on page load
4. **Monitor Cache Hit Rate:** Should be >95%
5. **Use Redis for Sessions:** Faster than DB lookups

---

## Security Checklist

- ✅ JWT secrets stored in environment variables
- ✅ Access tokens expire in 30 minutes
- ✅ Refresh tokens stored in httpOnly cookies
- ✅ HTTPS enabled in production
- ✅ Rate limiting configured
- ✅ Audit logging enabled
- ✅ CORS properly configured

---

**Print this page for quick reference while developing!**
