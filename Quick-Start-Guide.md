# 📘 1. Overview & Quick Start

**Last Updated:** October 10, 2025
**Owner:** Daljeet Singh
**Status:** 🟢 Complete

---

## 🆕 What's New? Hierarchical Permissions & Ownership Cascade

**Major Update:** The RBAC system now supports hierarchical permissions and ownership cascade!

**Benefits:**
- ✅ **96% reduction** in permission tokens (26 → 1)
- ✅ **99% reduction** in role assignments (100 → 1)
- ✅ **99.96% total** reduction in complexity!

**Example:**
```typescript
// Before: 2,600 configurations for 100 locations
// After: 1 configuration covers everything!

{
  ownerType: "company",
  ownerId: "company-123",
  bindings: ["category:payments.permission:admin"]
}
```

**[[Learn more →|Hierarchical-Permissions]]**

---

## 1.1 What is the Feature Permissions Framework?

### Overview

The **Feature Permissions Framework** is a comprehensive RBAC (Role-Based Access Control) system that provides fine-grained permission management for the GHL platform. It replaces the legacy boolean permission system with a modern, scalable, token-based approach.

### Core Components

1. **Hierarchical Permission System** 🆕

   - Category-level tokens (all features in category)
   - Module-level tokens (all features in module)
   - Feature-level tokens (specific feature)
   - Permission hierarchy (admin → manage → delete → edit → view)

2. **Ownership Cascade System** 🆕

   - Global ownership (GHL platform-wide)
   - Company ownership (agency + all locations)
   - Location ownership (specific location only)

3. **JWT Authentication System**

   - Access tokens (30 min expiry) with embedded permissions
   - Refresh tokens (30 day expiry) for seamless auth renewal
   - Stateless authentication for scalability

4. **RBAC Permission Engine**

   - Token-based permissions: `category:module:feature:permission`
   - Role-based assignments with scope isolation
   - Policy-based conditional access

5. **Dynamic UI Components**

   - Permission-controlled navigation, tabs, buttons, forms
   - Database-driven UI instead of hardcoded 14K-line files
   - Real-time visibility and ordering control

4. **Migration Tools**
   - Automated conversion from legacy permissions
   - Navigation data export and import
   - Comprehensive mapping of old → new permissions

---

## 1.2 Key Benefits & Use Cases

### 💡 Benefits

| Benefit                  | Description                                              | Impact                                    |
| ------------------------ | -------------------------------------------------------- | ----------------------------------------- |
| **Granular Control**     | Control access at navigation, tab, button, and API level | Better security & UX                      |
| **Scalability**          | Token-based system with Redis caching                    | Handles millions of permission checks/sec |
| **Developer Experience** | Type-safe, easy-to-use APIs                              | Faster feature development                |
| **Multi-Tenancy**        | Scope isolation (Global → Org → Company → Location)      | Perfect for SaaS                          |
| **Dynamic UI**           | Change navigation without code deployments               | Rapid experimentation                     |
| **Compliance**           | Built-in audit logging                                   | SOC2, GDPR ready                          |

### 🎯 Use Cases

#### Use Case 1: Role-Based Feature Access

```
Scenario: Sales team needs access to contacts but not billing
Solution: Create "Sales Rep" role with CRM permissions only
Result: Clean UI showing only relevant features
```

#### Use Case 2: Multi-Tenant Agency Platform

```
Scenario: Agency sub-accounts need different feature sets based on plan
Solution: Scope-based permissions with plan conditions
Result: Automatic feature gating by subscription tier
```

#### Use Case 3: Dynamic Navigation

```
Scenario: 14K-line navigation.ts file is hard to maintain
Solution: Migrate to dynamic DB-driven navigation
Result: Update menus via API, no deployments needed
```

#### Use Case 4: Beta Feature Rollout

```
Scenario: Test new feature with select users
Solution: Create beta role, toggle component visibility
Result: Gradual rollout with easy rollback
```

---

## 1.3 5-Minute Quick Start

### Prerequisites

- Backend service running on port 3000
- Firestore database accessible
- Node.js & npm installed

### Step 1: Generate JWT Token (30 seconds)

```bash
curl -X POST https://dev.leadconnectorhq.com/rbac/auth/token \
  -H "Content-Type: application/json" \
  -d '{
    "principalType": "user",
    "principalId": "usr_test123",
    "scopeChain": [{"scopeType": "global"}]
  }'
```

**Response:**

```json
{
  "accessToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "refreshToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "expiresIn": 1800,
  "tokenType": "Bearer"
}
```

### Step 2: Create a Role (60 seconds)

```bash
curl -X POST https://dev.leadconnectorhq.com/rbac/roles \
  -H "Content-Type: application/json" \
  -d '{
    "roleId": "invoice-manager",
    "name": "Invoice Manager",
    "description": "Can view and create invoices",
    "bindings": [
      "category:payments.module:invoice.feature:invoice.permission:view",
      "category:payments.module:invoice.feature:invoice.permission:create",
      "category:payments.module:invoice.feature:invoice.permission:edit"
    ],
    "metadata": {
      "category": "payments",
      "departmentrestricted": false
    }
  }'
```

### Step 3: Assign Role to User (30 seconds)

```bash
curl -X POST https://dev.leadconnectorhq.com/rbac/roles/grant \
  -H "Content-Type: application/json" \
  -d '{
    "principalType": "user",
    "principalId": "usr_test123",
    "scopeType": "global",
    "roleId": "invoice-manager"
  }'
```

### Step 4: Check Permission (30 seconds)

```bash
curl -X POST https://dev.leadconnectorhq.com/rbac/check-access \
  -H "Content-Type: application/json" \
  -d '{
    "principalType": "user",
    "principalId": "usr_test123",
    "scopeChain": [{"scopeType": "global"}],
    "resource": "category:payments.module:invoice.feature:invoice.permission:create"
  }'
```

**Response:**

```json
{
  "allow": true,
  "matched": [
    "category:payments.module:invoice.feature:invoice.permission:create"
  ],
  "evaluatedAt": "2025-10-10T10:30:00Z"
}
```

### Step 5: Get Dynamic Navigation (60 seconds)

```bash
curl "https://dev.leadconnectorhq.com/rbac/ui/navigation?principalType=user&principalId=usr_test123&scopeChain=%5B%7B%22scopeType%22%3A%22global%22%7D%5D&scope=location"
```

**Response:** Returns only navigation items the user has permissions for!

---

## 1.4 Architecture Overview Diagram

```
┌─────────────────────────────────────────────────────────────────┐
│                         Frontend Layer                           │
│  ┌─────────────┐  ┌──────────────┐  ┌─────────────────────┐   │
│  │ React App   │  │ JWT Storage  │  │ Dynamic Navigation  │   │
│  │ - Axios     │→ │ - Cookies    │→ │ - useNavigation()   │   │
│  │ - Auth      │  │ - Refresh    │  │ - DynamicSidebar    │   │
│  └─────────────┘  └──────────────┘  └─────────────────────┘   │
└──────────────────────────────┬──────────────────────────────────┘
                               │ HTTPS + Bearer Token
┌──────────────────────────────┴──────────────────────────────────┐
│                         API Gateway Layer                        │
│  ┌──────────────────┐      ┌──────────────────────────┐        │
│  │ JWT Middleware   │  →   │ Permission Guard         │        │
│  │ - Verify Token   │      │ - Check Access           │        │
│  │ - Extract Claims │      │ - Cache Lookup           │        │
│  └──────────────────┘      └──────────────────────────┘        │
└──────────────────────────────┬──────────────────────────────────┘
                               │
┌──────────────────────────────┴──────────────────────────────────┐
│                      RBAC Core Services                          │
│  ┌─────────────────┐  ┌─────────────────┐  ┌────────────────┐ │
│  │ RbacAuthService │  │ RbacService     │  │ RbacUIService  │ │
│  │ - Token Gen     │  │ - Check Access  │  │ - Get Nav      │ │
│  │ - Refresh       │  │ - Role Mgmt     │  │ - Get Tabs     │ │
│  │ - Verify        │  │ - Policy Eval   │  │ - Ordering     │ │
│  └─────────────────┘  └─────────────────┘  └────────────────┘ │
└──────────────┬────────────────┬────────────────────┬────────────┘
               │                │                    │
      ┌────────┴────┐   ┌───────┴──────┐    ┌───────┴───────┐
      │ Redis Cache │   │  Firestore   │    │  Audit Logs   │
      │ - Perms     │   │  - Roles     │    │  - CloudLog   │
      │ - Tokens    │   │  - Policies  │    │  - Analytics  │
      │ - TTL 15min │   │  - UIComp    │    │               │
      └─────────────┘   └──────────────┘    └───────────────┘
```

### Data Flow

1. **Authentication**

   ```
   User Login → Generate JWT → Embed Permissions → Return Token
   ```

2. **Permission Check**

   ```
   API Request → Extract JWT → Check Cache → Evaluate Policy → Allow/Deny
   ```

3. **Dynamic Navigation**
   ```
   Page Load → Fetch Components → Filter by Permissions → Render UI
   ```

---

## Quick Navigation

- **Next:** [2. Core Concepts](#) - Understand permission tokens and component IDs
- **Jump to:** [3. JWT Authentication](#) - Deep dive into JWT system
- **Jump to:** [6. Navigation Migration](#) - Migrate your hardcoded navigation

---

## Related Resources

- 📖 [API Reference](#) - Complete API documentation
- 🛠️ [Postman Collection](#) - Import and test all APIs
- 📝 [Code Examples](#) - Copy-paste ready code
- ❓ [FAQ](#) - Common questions answered

---

## 💡 Quick Tips

> **Tip:** Start with the Quick Start above and create your first role in 5 minutes!

> **Warning:** Always use HTTPS in production and store JWT secrets securely.

> **Note:** The framework supports both system-wide and tenant-specific roles.
