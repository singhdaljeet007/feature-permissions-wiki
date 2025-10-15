# 📘 3. JWT Authentication System

**Last Updated:** October 10, 2025
**Owner:** Daljeet Singh
**Status:** 🟢 Complete

---

## Overview

The JWT (JSON Web Token) Authentication System provides stateless authentication with embedded permissions for the Feature Permissions Framework.

### Key Features

- ✅ **Access Tokens** - Short-lived (30 min) with embedded permissions
- ✅ **Refresh Tokens** - Long-lived (30 days) for seamless renewal
- ✅ **Stateless** - No server-side session storage required
- ✅ **Secure** - HMAC-SHA256 signing, httpOnly cookies recommended
- ✅ **Performance** - Redis caching for permission lookups

---

## 3.1 JWT Architecture

### Token Types

| Token Type        | Expiry     | Purpose                         | Storage                   |
| ----------------- | ---------- | ------------------------------- | ------------------------- |
| **Access Token**  | 30 minutes | API requests, permission checks | Memory or httpOnly cookie |
| **Refresh Token** | 30 days    | Renew expired access tokens     | httpOnly cookie (secure)  |

### Access Token Payload

```typescript
{
  principalType: 'user' | 'apiKey' | 'serviceAccount',
  principalId: string,
  scopeChain: Array<{ scopeType: string; scopeId?: string }>,
  permissions: string[], // All effective permissions
  iat: number, // Issued at timestamp
  exp: number, // Expiration timestamp
  jti: string // Unique token ID
}
```

### Refresh Token Payload

```typescript
{
  principalType: string,
  principalId: string,
  tokenVersion: number, // For revocation
  iat: number,
  exp: number,
  jti: string
}
```

---

## 3.2 Token Generation

### API Endpoint

```
POST /rbac/auth/token
```

### Request

```typescript
{
  principalType: 'user' | 'apiKey' | 'serviceAccount',
  principalId: string,
  scopeChain: Array<{
    scopeType: 'global' | 'organization' | 'company' | 'location',
    scopeId?: string
  }>,
  metadata?: object
}
```

### Example: Generate Token

```bash
curl -X POST https://dev.leadconnectorhq.com/rbac/auth/token \
  -H "Content-Type: application/json" \
  -d '{
    "principalType": "user",
    "principalId": "usr_abc123",
    "scopeChain": [
      {"scopeType": "location", "scopeId": "loc_xyz789"}
    ]
  }'
```

### Response

```json
{
  "accessToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJwcmluY2lwYWxUeXBlIjoidXNlciIsInByaW5jaXBhbElkIjoidXNyX2FiYzEyMyIsInNjb3BlQ2hhaW4iOlt7InNjb3BlVHlwZSI6ImxvY2F0aW9uIiwic2NvcGVJZCI6ImxvY194eXo3ODkifV0sInBlcm1pc3Npb25zIjpbImNhdGVnb3J5OnBheW1lbnRzLm1vZHVsZTppbnZvaWNlLmZlYXR1cmU6aW52b2ljZS5wZXJtaXNzaW9uOnZpZXciXSwiaWF0IjoxNjk2OTUwMDAwLCJleHAiOjE2OTY5NTE4MDAsImp0aSI6InRva2VuXzEyMyJ9.signature",
  "refreshToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.refresh_payload.signature",
  "expiresIn": 1800,
  "tokenType": "Bearer"
}
```

### Backend Implementation

```typescript
import { RbacAuthService } from '@/rbac/rbac-auth.service'

@Injectable()
export class AuthService {
  constructor(private rbacAuthService: RbacAuthService) {}

  async login(userId: string, locationId: string) {
    const tokens = await this.rbacAuthService.generateTokens({
      principalType: 'user',
      principalId: userId,
      scopeChain: [{ scopeType: 'location', scopeId: locationId }],
    })

    return tokens
  }
}
```

---

## 3.3 Token Verification

### API Endpoint

```
POST /rbac/auth/verify
```

### Request

```bash
curl -X POST https://dev.leadconnectorhq.com/rbac/auth/verify \
  -H "Content-Type: application/json" \
  -d '{"token": "eyJhbGci..."}'
```

### Response

```json
{
  "valid": true,
  "payload": {
    "principalType": "user",
    "principalId": "usr_abc123",
    "scopeChain": [{ "scopeType": "location", "scopeId": "loc_xyz789" }],
    "permissions": [
      "category:payments.module:invoice.feature:invoice.permission:view"
    ],
    "iat": 1696950000,
    "exp": 1696951800
  }
}
```

### Embedded Permissions

Access tokens include all effective permissions for the principal, eliminating the need for additional database queries on every request.

**Benefits:**

- ⚡ **Fast** - No database lookup needed
- 📉 **Scalable** - Reduces database load
- 🔒 **Consistent** - Permissions snapshot at token generation time

**Trade-offs:**

- 🔄 **Not Real-Time** - Permission changes require new token
- 📦 **Token Size** - Large permission sets increase token size

---

## 3.4 Token Refresh

### Why Refresh Tokens?

- ✅ Seamless user experience (no forced re-login)
- ✅ Security (short-lived access tokens)
- ✅ Revocation capability (invalidate refresh tokens)

### API Endpoint

```
POST /rbac/auth/refresh
```

### Request

```bash
curl -X POST https://dev.leadconnectorhq.com/rbac/auth/refresh \
  -H "Content-Type: application/json" \
  -d '{"refreshToken": "eyJhbGci..."}'
```

### Response

```json
{
  "accessToken": "eyJhbGci...new_token",
  "expiresIn": 1800,
  "tokenType": "Bearer"
}
```

### Refresh Flow Diagram

```
┌─────────────┐
│  Client     │
└──────┬──────┘
       │ 1. Request with expired access token
       ↓
┌─────────────────┐
│  API Gateway    │ 2. Detect 401 Unauthorized
└──────┬──────────┘
       │ 3. Auto-send refresh token
       ↓
┌─────────────────┐
│  Auth Service   │ 4. Validate refresh token
└──────┬──────────┘ 5. Generate new access token
       │
       ↓
┌─────────────────┐
│  Client         │ 6. Retry original request
└─────────────────┘    with new access token
```

### Best Practices

1. **Store Refresh Tokens Securely**

   - httpOnly cookies (preferred)
   - Encrypted local storage (mobile apps)
   - Never in regular localStorage or sessionStorage

2. **Handle Token Expiry Gracefully**

   - Automatic retry with refresh
   - Queue pending requests during refresh
   - Redirect to login if refresh fails

3. **Implement Token Rotation**
   - Issue new refresh token periodically
   - Invalidate old refresh tokens
   - Detect token reuse (security)

---

## 3.5 Frontend Integration

### React Hook: useAuth

```typescript
import { useState, useEffect } from 'react'
import axios from 'axios'

export function useAuth() {
  const [accessToken, setAccessToken] = useState<string | null>(null)
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    const token = localStorage.getItem('accessToken')
    setAccessToken(token)
    setLoading(false)
  }, [])

  const login = async (userId: string, locationId: string) => {
    const { data } = await axios.post('/rbac/auth/token', {
      principalType: 'user',
      principalId: userId,
      scopeChain: [{ scopeType: 'location', scopeId: locationId }],
    })

    setAccessToken(data.accessToken)
    localStorage.setItem('accessToken', data.accessToken)
    document.cookie = `refreshToken=${data.refreshToken}; HttpOnly; Secure; SameSite=Strict`
  }

  const logout = async () => {
    const refreshToken = getCookie('refreshToken')
    await axios.post('/rbac/auth/revoke', { refreshToken })
    setAccessToken(null)
    localStorage.removeItem('accessToken')
    document.cookie = 'refreshToken=; Max-Age=0'
  }

  return { accessToken, loading, login, logout }
}
```

### Axios Interceptor (Auto-Refresh)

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
let isRefreshing = false
let failedQueue: any[] = []

const processQueue = (error: any, token: string | null = null) => {
  failedQueue.forEach((prom) => {
    if (error) {
      prom.reject(error)
    } else {
      prom.resolve(token)
    }
  })
  failedQueue = []
}

axios.interceptors.response.use(
  (response) => response,
  async (error) => {
    const originalRequest = error.config

    if (error.response?.status === 401 && !originalRequest._retry) {
      if (isRefreshing) {
        return new Promise((resolve, reject) => {
          failedQueue.push({ resolve, reject })
        })
          .then((token) => {
            originalRequest.headers.Authorization = `Bearer ${token}`
            return axios(originalRequest)
          })
          .catch((err) => Promise.reject(err))
      }

      originalRequest._retry = true
      isRefreshing = true

      try {
        const refreshToken = getCookie('refreshToken')
        const { data } = await axios.post('/rbac/auth/refresh', {
          refreshToken,
        })

        localStorage.setItem('accessToken', data.accessToken)
        axios.defaults.headers.common.Authorization = `Bearer ${data.accessToken}`
        processQueue(null, data.accessToken)

        originalRequest.headers.Authorization = `Bearer ${data.accessToken}`
        return axios(originalRequest)
      } catch (err) {
        processQueue(err, null)
        // Redirect to login
        window.location.href = '/login'
        return Promise.reject(err)
      } finally {
        isRefreshing = false
      }
    }

    return Promise.reject(error)
  },
)

function getCookie(name: string): string | null {
  const match = document.cookie.match(new RegExp('(^| )' + name + '=([^;]+)'))
  return match ? match[2] : null
}
```

### Token Storage Comparison

| Method              | Security   | Pros                          | Cons                                 |
| ------------------- | ---------- | ----------------------------- | ------------------------------------ |
| **httpOnly Cookie** | ⭐⭐⭐⭐⭐ | XSS-proof, automatic sending  | CSRF risk (mitigate with SameSite)   |
| **Memory only**     | ⭐⭐⭐⭐   | No persistence, XSS-resistant | Lost on refresh                      |
| **localStorage**    | ⭐⭐       | Persists across tabs          | Vulnerable to XSS                    |
| **sessionStorage**  | ⭐⭐⭐     | Tab-scoped                    | Vulnerable to XSS, lost on tab close |

**Recommendation:** httpOnly cookies for refresh tokens, memory or short-lived localStorage for access tokens.

---

## 3.6 Security Best Practices

### 1. Secret Key Management

```bash
# Generate strong secrets (64 bytes minimum)
node -e "console.log(require('crypto').randomBytes(64).toString('hex'))"

# Environment variables (NEVER hardcode)
JWT_ACCESS_SECRET=your_64_byte_hex_access_secret_here
JWT_REFRESH_SECRET=your_64_byte_hex_refresh_secret_here
```

### 2. Token Rotation

Rotate refresh tokens periodically to limit exposure:

```typescript
// Issue new refresh token every 7 days
const REFRESH_ROTATION_DAYS = 7

if (
  Date.now() - refreshToken.iat * 1000 >
  REFRESH_ROTATION_DAYS * 24 * 60 * 60 * 1000
) {
  // Issue new refresh token
  const newRefreshToken = await generateRefreshToken(principal)
  // Invalidate old token
  await revokeToken(refreshToken.jti)
}
```

### 3. XSS Protection

- ✅ Use httpOnly cookies for refresh tokens
- ✅ Sanitize all user inputs
- ✅ Use Content Security Policy (CSP)
- ✅ Regular security audits

### 4. CORS Configuration

```typescript
// NestJS CORS setup
app.enableCors({
  origin: ['https://your-domain.com'],
  credentials: true, // Allow cookies
  methods: ['GET', 'POST', 'PUT', 'DELETE'],
  allowedHeaders: ['Content-Type', 'Authorization'],
})
```

### 5. Rate Limiting

```typescript
// Prevent brute force attacks
@UseGuards(ThrottlerGuard)
@Throttle(5, 60) // 5 requests per 60 seconds
@Post('auth/token')
async generateToken() {
  // ...
}
```

### 6. Token Blacklisting

For immediate revocation (logout, security breach):

```typescript
// Redis-based token blacklist
async revokeToken(jti: string, expiry: number) {
  const ttl = expiry - Math.floor(Date.now() / 1000)
  await this.redis.setex(`blacklist:${jti}`, ttl, '1')
}

// Check on every request
async isTokenBlacklisted(jti: string): Promise<boolean> {
  const result = await this.redis.get(`blacklist:${jti}`)
  return result === '1'
}
```

---

## Quick Reference

### Common Commands

```bash
# Generate token
curl -X POST /rbac/auth/token -d '{"principalType":"user","principalId":"usr_123",...}'

# Verify token
curl -X POST /rbac/auth/verify -d '{"token":"eyJhbGci..."}'

# Refresh token
curl -X POST /rbac/auth/refresh -d '{"refreshToken":"eyJhbGci..."}'

# Revoke token
curl -X POST /rbac/auth/revoke -d '{"refreshToken":"eyJhbGci..."}'
```

### Token Lifespans

- **Access Token:** 30 minutes
- **Refresh Token:** 30 days
- **Customize in env:** `JWT_ACCESS_EXPIRY`, `JWT_REFRESH_EXPIRY`

---

## Troubleshooting

### Token Expired Error

```json
{
  "error": {
    "code": "TOKEN_EXPIRED",
    "message": "Access token has expired"
  }
}
```

**Solution:** Use refresh token to get new access token.

### Invalid Token Signature

```json
{
  "error": {
    "code": "INVALID_TOKEN",
    "message": "Token signature verification failed"
  }
}
```

**Solution:**

- Verify JWT secret matches between services
- Check token wasn't tampered with
- Ensure token is complete (not truncated)

### Refresh Token Revoked

```json
{
  "error": {
    "code": "TOKEN_REVOKED",
    "message": "Refresh token has been revoked"
  }
}
```

**Solution:** User must re-authenticate (redirect to login).

---

## Related Pages

- **Next:** [4. RBAC Core System](#) - Permission checks and role management
- **See Also:** [12. Troubleshooting](#) - Common JWT issues
- **Reference:** [8. API Reference](#) - Complete endpoint documentation

---

## 💡 Key Takeaways

> **Security First:** Always use httpOnly cookies for refresh tokens in production.

> **Performance:** Embedded permissions in JWT eliminate database lookups on every request.

> **User Experience:** Implement automatic token refresh for seamless experience.

> **Monitoring:** Track token generation rate, refresh rate, and revocation events.
