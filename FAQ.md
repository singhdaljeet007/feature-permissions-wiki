# ❓ Frequently Asked Questions

**Last Updated:** October 13, 2025
**Owner:** Daljeet Singh
**Status:** 🟢 Complete

---

## General Questions

### What is the Feature Permissions Framework?

The Feature Permissions Framework is a modern, token-based RBAC (Role-Based Access Control) system that provides granular permission control, JWT authentication, and dynamic UI rendering for the GHL Platform. It replaces legacy boolean permission systems with a flexible, scalable, multi-tenant authorization solution.

### Why did we build this?

**Problems with the old system:**
- 50 hardcoded boolean flags (inflexible)
- 14,000 lines of hardcoded navigation config
- No multi-tenant support
- No audit trail
- Difficult to maintain and scale

**New system provides:**
- 1,178 granular permissions
- Database-driven dynamic UI
- Multi-tenant scope isolation
- Full audit capabilities
- 95%+ cache hit rate, sub-5ms latency

### Who should use this?

- **Backend Developers:** Protect API endpoints with guards and decorators
- **Frontend Developers:** Render UI components based on permissions
- **Product Managers:** Define roles and permissions without code changes
- **Platform Admins:** Manage user permissions across organizations

---

## Permission Tokens

### What is a permission token?

A permission token is a structured string that uniquely identifies a specific permission:

```
category:{categoryId}.module:{moduleId}.feature:{featureId}.permission:{access}
```

**Example:**
```
category:payments.module:invoice.feature:invoice.permission:view
```

### How are permission tokens different from the old boolean flags?

**Old system:**
```typescript
canViewInvoices: boolean
canCreateInvoices: boolean
```

**New system:**
```typescript
'category:payments.module:invoice.feature:invoice.permission:view'
'category:payments.module:invoice.feature:invoice.permission:create'
```

The new tokens are:
- **Hierarchical:** Organized by category → module → feature
- **Granular:** Specific to exact operation
- **Flexible:** Easy to add new permissions without schema changes
- **Searchable:** Pattern-based querying

### Can I use wildcards in permission tokens?

**No, wildcards are not currently supported.** Each permission must be explicitly defined.

```typescript
// ❌ Not supported
'category:payments.module:*.permission:view'

// ✅ Correct
'category:payments.module:invoice.feature:invoice.permission:view'
'category:payments.module:orders.feature:orders.permission:view'
```

### How many permission tokens are there?

Currently **1,178 permission tokens** across all categories:
- Payments: ~200 tokens
- CRM: ~300 tokens
- Automation: ~150 tokens
- Marketing: ~180 tokens
- Sites: ~150 tokens
- Reporting: ~100 tokens
- Settings: ~98 tokens

See [[Permission Tokens]] for the complete list.

---

## Roles

### What's the difference between a role and a permission?

- **Permission:** A single access grant (e.g., "can view invoices")
- **Role:** A collection of permissions (e.g., "Invoice Manager" includes view, create, edit permissions)

**Think of it like:**
- Permissions = Individual LEGO blocks
- Roles = Pre-built LEGO sets

### Should I create roles or grant permissions directly?

**Use roles for:**
- Standard permission patterns (e.g., "Manager", "Viewer")
- Multiple users with same access
- Long-term assignments

**Use direct permissions for:**
- Temporary access (contractors)
- Unique one-off needs
- Testing new permission combinations

**Best practice:** Use roles for 95% of cases, direct permissions for exceptions.

### What's a system role vs tenant role?

**System Roles:**
- Created by platform admins
- Available to all tenants
- Examples: `invoice-manager`, `crm-admin`

**Tenant Roles:**
- Created by organization/company admins
- Only available within that tenant
- Examples: `acme-custom-billing`, `partner-xyz-sales`

### Can a user have multiple roles?

**Yes!** Users can have multiple roles at different scopes:

```typescript
// User has different roles at different levels
Location scope: 'invoice-manager'
Company scope: 'reports-viewer'
Global scope: 'platform-user'

// Effective permissions are union of all roles
```

### How do I rename or delete a role?

**Rename:**
```bash
# Currently requires creating new role + migrating assignments
# Not supported directly to avoid breaking references
```

**Delete:**
```bash
# 1. Ensure no active assignments
DELETE /rbac/roles/{roleId}

# 2. System will reject if assignments exist
```

---

## Scopes

### What is a scope?

A scope defines the **boundary** where permissions apply. Think of it as the "where" of permissions:

```
Global (entire platform)
  └── Organization (white-label partner)
      └── Company (agency)
          └── Location (sub-account)
```

### What's a scope chain?

A scope chain is the hierarchical path from specific to general:

```typescript
[
  { scopeType: 'location', scopeId: 'loc_123' },  // Most specific
  { scopeType: 'company', scopeId: 'comp_456' },
  { scopeType: 'organization', scopeId: 'org_789' },
  { scopeType: 'global' }  // Least specific
]
```

Permissions are resolved **from most specific → least specific** (location first, then company, then org, then global).

### Do permissions inherit across scopes?

**No, scopes do NOT inherit permissions.** Each scope is isolated.

```typescript
// ❌ Wrong assumption
// "If I have permissions at company level, I automatically have them at location level"

// ✅ Correct
// Each scope requires explicit permission grants
// Permissions are *searched* across scope chain, not inherited
```

### Which scope should I use?

| Scope        | Use Case                               |
| ------------ | -------------------------------------- |
| **Global**   | Platform administrators                |
| **Organization** | White-label partner admins       |
| **Company**  | Agency-wide access                     |
| **Location** | Sub-account specific access            |

**Rule of thumb:** Use the most specific scope that makes sense.

---

## JWT Authentication

### How long do tokens last?

- **Access Token:** 30 minutes
- **Refresh Token:** 30 days

These are configurable via environment variables:
```bash
ACCESS_TOKEN_EXPIRY=30m
REFRESH_TOKEN_EXPIRY=30d
```

### What happens when access token expires?

The frontend automatically refreshes using the refresh token:

1. API request returns 401 Unauthorized
2. Axios interceptor catches error
3. Refresh token sent to `/rbac/auth/refresh`
4. New access token returned
5. Original request retried with new token

**User experience:** Seamless, no forced re-login.

### Are permissions embedded in JWT?

**Yes!** Access tokens include all effective permissions in the payload:

```json
{
  "principalType": "user",
  "principalId": "usr_123",
  "permissions": [
    "category:payments.module:invoice.feature:invoice.permission:view",
    "category:payments.module:invoice.feature:invoice.permission:create"
  ],
  "exp": 1696951800
}
```

**Benefits:**
- ⚡ Fast: No database lookup on every request
- 📉 Scalable: Reduces database load

**Trade-offs:**
- 🔄 Not real-time: Permission changes require new token
- 📦 Larger token size

### How do I revoke a token?

```bash
# Revoke refresh token (forces re-login)
POST /rbac/auth/revoke
{
  "refreshToken": "eyJhbGci..."
}

# Token blacklisting (for access tokens)
# Automatically handled when refresh token is revoked
```

---

## Performance

### What's the expected latency?

| Operation                    | Latency  |
| ---------------------------- | -------- |
| **Permission check (cached)** | 1-2 ms   |
| **Permission check (Redis)**  | 5-10 ms  |
| **Permission check (DB)**     | 50-100 ms|
| **Bulk check (10 items)**     | 3-5 ms   |
| **Token generation**          | 20-30 ms |

**Cache hit rate target:** 95%+

### How can I improve performance?

1. **Use bulk permission checks:**
   ```typescript
   // ✅ Good: 1 request
   checkAccessBulk(['btn1', 'btn2', 'btn3'])
   
   // ❌ Bad: 3 requests
   checkAccess('btn1')
   checkAccess('btn2')
   checkAccess('btn3')
   ```

2. **Enable Redis caching:**
   ```bash
   REDIS_HOST=localhost
   REDIS_PORT=6379
   ```

3. **Client-side caching:**
   ```typescript
   // Cache results for 5 minutes
   const cache = new Map();
   ```

4. **Lazy load components:**
   ```typescript
   // Load navigation first, tabs on demand
   ```

### Why is my permission check slow?

**Possible causes:**
1. Redis not configured → falling back to Firestore
2. Cache not warmed up → first request is slow
3. Firestore indexes missing
4. Too many individual checks → use bulk instead

**Check cache hit rate:**
```bash
GET /rbac/health
# Look for "cacheHitRate" in response
```

---

## UI Components

### What are component IDs?

Component IDs identify UI elements that require permission checks:

```typescript
'nav.payments.invoices'        // Navigation item
'tab.invoice.invoice'          // Tab
'btn.invoice.invoice.create'   // Button
'page.invoice.invoice.list'    // Page
```

### How do component IDs map to permissions?

Components are registered with permission requirements:

```typescript
{
  componentId: 'btn.invoice.invoice.create',
  permissions: {
    any: ['category:payments.module:invoice.feature:invoice.permission:create']
  }
}

// When checking access:
checkAccess('btn.invoice.invoice.create')
  → Checks if user has 'invoice.permission:create'
```

### Can I change navigation without code deployment?

**Yes!** Navigation is stored in the database:

```bash
# Add new nav item
POST /rbac/components
{
  "componentId": "nav.new-feature",
  "componentType": "nav",
  "permissions": {...},
  "meta": { "label": "New Feature" }
}

# Users see it immediately (after cache refresh)
```

---

## Troubleshooting

### Permission denied but user should have access

**Check:**
1. Role assignments: `GET /rbac/assignments?principalId=usr_123`
2. Role bindings: `GET /rbac/roles/{roleId}`
3. Scope chain: Ensure correct scope in request
4. Component registration: `GET /rbac/components/{componentId}`
5. Cache: Clear cache and retry

### Token verification failed

**Possible causes:**
1. Token expired → use refresh token
2. Invalid signature → check JWT secret
3. Token blacklisted → user logged out

**Solution:**
```typescript
// Try refreshing token
POST /rbac/auth/refresh
{
  "refreshToken": "..."
}
```

### Navigation not showing

**Check:**
1. Components registered: `GET /rbac/components?componentType=nav`
2. User has permissions: `POST /rbac/check-access`
3. Browser console for errors
4. Network tab for API failures

### Redis connection errors

**Check:**
```bash
# Verify Redis is running
redis-cli ping
# Should return: PONG

# Check connection settings
echo $REDIS_HOST
echo $REDIS_PORT
```

---

## Migration

### Can I migrate gradually?

**Yes!** The framework supports parallel running:
1. Deploy new system alongside legacy
2. Create permission mappings
3. Migrate users in batches (10% → 25% → 50% → 100%)
4. Keep rollback ready

See [[Migration from Legacy]] for complete guide.

### Will there be downtime during migration?

**No.** The migration is designed for zero downtime:
- Both systems run in parallel
- Gradual user rollout
- Instant rollback capability
- No service interruption

### What happens to my old permissions?

Old permissions are mapped to new tokens:

```typescript
// Legacy
canViewInvoices: true

// Maps to
'category:payments.module:invoice.feature:invoice.permission:view'
```

Legacy fields are deprecated but not removed immediately (kept for 2 months after full cutover).

---

## Security

### Is this system secure?

**Yes!** Security measures include:
- HMAC-SHA256 JWT signing
- httpOnly cookies for refresh tokens
- Rate limiting on auth endpoints
- Token blacklisting for revocation
- Audit logging for all changes
- Scope-based tenant isolation

### How do I prevent XSS attacks?

1. **Store refresh tokens in httpOnly cookies** (not localStorage)
2. Use Content Security Policy (CSP)
3. Sanitize all user inputs
4. Keep dependencies updated

### How do I handle data breaches?

1. **Revoke all tokens:**
   ```bash
   POST /rbac/auth/revoke-all
   ```
2. **Force password resets**
3. **Rotate JWT secrets**
4. **Audit permission changes**

---

## Development

### How do I test permissions locally?

```bash
# 1. Generate test token
curl -X POST https://dev.leadconnectorhq.com/rbac/auth/token \
  -H "Content-Type: application/json" \
  -d '{
    "principalType": "user",
    "principalId": "test_user",
    "scopeChain": [{"scopeType": "global"}]
  }'

# 2. Use token in requests
curl -X GET https://dev.leadconnectorhq.com/invoices \
  -H "Authorization: Bearer eyJhbGci..."
```

### How do I debug permission issues?

**Backend:**
```typescript
// Enable debug logging
process.env.RBAC_DEBUG = 'true';

// Logs will show:
// - Permission check inputs
// - Cache hits/misses
// - Scope resolution
// - Final decision
```

**Frontend:**
```typescript
// Check permission results
const results = await checkBulkAccess([...]);
console.log('Permission results:', results);
```

### Are there Postman collections?

**Yes!** Complete collection available:
- [Postman Collection](https://github.com/your-org/repo/blob/main/apps/feature-permissions/documentation/examples/postman-collection.json)
- Includes 30+ requests
- Pre-configured with examples

---

## Best Practices

### Should I check permissions in frontend or backend?

**Both!**

- **Frontend:** For UX (show/hide UI elements)
- **Backend:** For security (enforce access control)

**Never rely on frontend checks alone.**

### How often should I audit permissions?

**Recommendations:**
- **Weekly:** Review denied access attempts
- **Monthly:** Audit admin role assignments
- **Quarterly:** Review unused permissions and roles
- **Annually:** Full security audit

### What's the best way to organize roles?

**Hierarchical approach:**
```
Basic User → Editor → Manager → Admin
```

**Composable approach:**
```
Small focused roles that combine:
- invoice-viewer + invoice-creator = invoice-editor
```

**Use system roles for common patterns, tenant roles for unique needs.**

---

## Next Steps

- **Get Started:** [[Quick Start Guide]] - 5-minute tutorial
- **Deep Dive:** [[Core Concepts]] - Understand the system
- **Implement:** [[Implementation Guide]] - Step-by-step setup
- **Examples:** [[Use Cases]] - Real-world patterns

---

## 💡 Still Have Questions?

If your question isn't answered here:
1. Check the [[Home]] page for related documentation
2. Ask in [#saas-mode](https://gohighlevel.slack.com/archives/C01E2LQG70B) Slack channel
3. Create a GitHub issue

---

_Last Updated: October 13, 2025_
_Maintained by: Daljeet Singh_

