# Feature Permissions Framework

**Complete RBAC + JWT Authentication System for GHL Platform**

[![Status](https://img.shields.io/badge/status-production--ready-brightgreen)]()
[![Coverage](https://img.shields.io/badge/coverage-95%25-brightgreen)]()
[![Docs](https://img.shields.io/badge/docs-complete-blue)]()

---

## 🎯 Quick Navigation

| I want to...                 | Go to                          |
| ---------------------------- | ------------------------------ |
| **Get started in 5 minutes** | [[Quick Start Guide]]          |
| **Use hierarchical permissions** 🆕 | [[Hierarchical Permissions]]   |
| **Understand core concepts** | [[Core Concepts]]              |
| **Migrate my navigation**    | [[Navigation Migration Guide]] |
| **See all API endpoints**    | [[API Reference]]              |
| **Get quick commands**       | [[Quick Reference]]            |
| **Understand JWT tokens**    | [[JWT Authentication]]         |
| **Implement in my code**     | [[Implementation Guide]]       |
| **See the architecture**     | [[Architecture]]               |
| **Troubleshoot issues**      | [[Troubleshooting]]            |

---

## 📖 What is This?

The **Feature Permissions Framework** is a modern, token-based RBAC (Role-Based Access Control) system that provides:

- ✅ **Hierarchical Permissions** - 🆕 Reduce 26 tokens to 1 (96% reduction!)
- ✅ **Ownership Cascade** - 🆕 Company roles auto-apply to all locations (99% reduction!)
- ✅ **Granular Permissions** - Control access at navigation, tab, button, and API level
- ✅ **JWT Authentication** - Stateless authentication with embedded permissions (30 min access, 30 day refresh)
- ✅ **Dynamic UI** - Database-driven navigation, no more 14K-line hardcoded files
- ✅ **Multi-Tenant** - Scope isolation (Global → Organization → Company → Location)
- ✅ **Scalable** - Redis caching, handles millions of permission checks/sec
- ✅ **Migration Tools** - Automated conversion from legacy boolean permissions

---

## 🚀 Quick Start

### Generate Your First Token (30 seconds)

```bash
curl -X POST https://dev.leadconnectorhq.com/rbac/auth/token \
  -H "Content-Type: application/json" \
  -d '{
    "principalType": "user",
    "principalId": "usr_123",
    "scopeChain": [{"scopeType": "global"}]
  }'
```

### Create a Role (60 seconds)

```bash
curl -X POST https://dev.leadconnectorhq.com/rbac/roles \
  -H "Content-Type: application/json" \
  -d '{
    "roleId": "invoice-manager",
    "name": "Invoice Manager",
    "bindings": [
      "category:payments.module:invoice.feature:invoice.permission:view",
      "category:payments.module:invoice.feature:invoice.permission:create"
    ]
  }'
```

**→ [[Quick Start Guide]] for complete 5-minute tutorial**

---

## 📚 Documentation Structure

### Getting Started (Start Here!)

- [[Quick Start Guide]] - Get RBAC working in 5 minutes
- [[Core Concepts]] - Understand permissions, roles, and scopes
- [[Quick Reference]] - Command cheat sheet for daily use

### Core System

- [[JWT Authentication]] - Token generation, verification, and refresh
- [[RBAC Core]] - Permission checks, role management, policies
- [[Dynamic UI Components]] - Permission-controlled navigation and tabs

### Implementation

- [[Implementation Guide]] - Step-by-step implementation
- [[Navigation Migration Guide]] - Migrate hardcoded navigation
- [[Frontend Integration]] - React hooks, axios interceptors
- [[Backend Integration]] - NestJS decorators and guards

### Reference

- [[API Reference]] - Complete endpoint documentation
- [[Permission Tokens]] - All 1,178 permission tokens
- [[Use Cases]] - Real-world examples
- [[Best Practices]] - Patterns and recommendations

### Advanced

- [[Architecture]] - System architecture deep dive
- [[Migration from Legacy]] - Migrate from old permission system
- [[Troubleshooting]] - Common issues and solutions
- [[FAQ]] - Frequently asked questions

---

## 🎓 Learning Paths

### Path 1: New Developer (30 minutes)

1. [[Quick Start Guide]] (5 min)
2. [[Core Concepts]] (10 min)
3. [[Quick Reference]] (5 min)
4. [[Implementation Guide]] - Backend + Frontend sections (10 min)

### Path 2: Implement RBAC (60 minutes)

1. [[Core Concepts]] (10 min)
2. [[JWT Authentication]] (15 min)
3. [[Implementation Guide]] (20 min)
4. [[API Reference]] (10 min)
5. [[Use Cases]] (5 min)

### Path 3: Migrate Navigation (45 minutes)

1. [[Quick Start Guide]] (5 min)
2. [[Navigation Migration Guide]] (25 min)
3. [[Dynamic UI Components]] (10 min)
4. [[Troubleshooting]] (5 min)

### Path 4: System Architect (120 minutes)

1. [[Architecture]] (40 min)
2. [[RBAC Core]] (30 min)
3. [[Best Practices]] (20 min)
4. [[Migration from Legacy]] (30 min)

---

## 🔑 Key Concepts

### Permission Token Format

```
category:{categoryId}.module:{moduleId}.feature:{featureId}.permission:{access}
```

**Example:**

```
category:payments.module:invoice.feature:invoice.permission:view
```

### UI Component ID Format

| Type       | Format                            | Example                      |
| ---------- | --------------------------------- | ---------------------------- |
| Navigation | `nav.{module}.{feature}`          | `nav.payments-core.payments` |
| Tab        | `tab.{module}.{feature}`          | `tab.invoice.invoice`        |
| Button     | `btn.{module}.{feature}.{action}` | `btn.invoice.invoice.create` |

**→ [[Core Concepts]] for complete details**

---

## 🛠️ Tools & Resources

- **[Postman Collection](https://github.com/your-org/repo/blob/main/apps/feature-permissions/documentation/examples/postman-collection.json)** - 30+ pre-configured API requests
- **[Migration Scripts](https://github.com/your-org/repo/tree/main/apps/feature-permissions/src/rbac/migration)** - Automated navigation migration
- **[Permission Tokens Reference](https://github.com/your-org/repo/blob/main/apps/feature-permissions/documentation/permissionTokens.json)** - All 1,178 tokens

---

## 📊 Stats

| Metric                  | Value |
| ----------------------- | ----- |
| **Permission Tokens**   | 1,178 |
| **API Endpoints**       | 30+   |
| **Documentation Pages** | 16    |
| **Code Examples**       | 100+  |
| **Migration Scripts**   | 5     |
| **Coverage**            | 95%   |

---

## 🤝 Contributing

Found an issue or want to improve the docs?

1. Create an issue in the repository
2. Submit a PR with your changes
3. Update the wiki pages
4. Notify the team in [#saas-mode](https://gohighlevel.slack.com/archives/C01E2LQG70B)

---

## ⚡ Quick Links

| Link                  | Description                |
| --------------------- | -------------------------- |
| [[Quick Start Guide]] | 5-minute quick start       |
| [[API Reference]]     | All endpoints              |
| [[Troubleshooting]]   | Common issues              |
| [[FAQ]]               | Frequently asked questions |
| [[Quick Reference]]   | Command cheat sheet        |

---

**Ready to get started? → [[Quick Start Guide]]**

---

_Last Updated: October 13, 2025_
_Maintained by: Daljeet Singh_
