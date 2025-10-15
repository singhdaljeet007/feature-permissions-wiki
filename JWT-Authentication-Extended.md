# JWT Authentication System - Technical Documentation

## Overview

The RBAC framework includes a JWT-based authentication system that provides secure, stateless authentication with permission caching. This system generates access tokens containing user permissions, eliminating the need for repeated database queries.

## Architecture

### Token Types

1. **Access Token**

   - **Purpose:** Authenticate API requests and provide permissions
   - **Expiry:** 30 minutes
   - **Storage:** Client-side (memory or localStorage)
   - **Contents:** Principal info, permissions, scope chain

2. **Refresh Token**
   - **Purpose:** Generate new access tokens without re-authentication
   - **Expiry:** 30 days
   - **Storage:** Client-side (secure storage recommended)
   - **Contents:** Principal info, scope chain, token ID

### Token Flow

```
┌─────────────┐
│   Client    │
└──────┬──────┘
       │
       │ 1. Request Token (principalId, scopeChain)
       ▼
┌─────────────────────┐
│  Auth Controller    │
└──────┬──────────────┘
       │
       │ 2. Get Permissions
       ▼
┌─────────────────────┐
│   RBAC Service      │ ──► Firestore (roles, assignments)
└──────┬──────────────┘
       │
       │ 3. Generate Tokens
       ▼
┌─────────────────────┐
│  JWT Service        │
└──────┬──────────────┘
       │
       │ 4. Return Tokens
       ▼
┌─────────────┐
│   Client    │ ──► Store tokens
└─────────────┘
```

## Token Payload Structure

### Access Token Payload

```typescript
{
  principalType: 'user',           // Type of principal
  principalId: 'usr_123456',       // Principal identifier
  scopeChain: [                    // Permission scope hierarchy
    { scopeType: 'location', scopeId: 'loc_123' },
    { scopeType: 'company', scopeId: 'comp_456' },
    { scopeType: 'organization', scopeId: 'org_789' },
    { scopeType: 'global' }
  ],
  permissions: [                   // All permission tokens
    'module:payments.permission:invoices.view',
    'module:payments.permission:invoices.create',
    'module:crm.permission:contacts.view'
  ],
  metadata: {                      // Optional metadata
    locationName: 'Dallas Office',
    companyName: 'ACME Corp'
  },
  iat: 1699999999,                 // Issued at (Unix timestamp)
  exp: 1700001799                  // Expires at (Unix timestamp)
}
```

### Refresh Token Payload

```typescript
{
  principalType: 'user',
  principalId: 'usr_123456',
  scopeChain: [...],
  metadata: {...},
  tokenId: 'uuid-v4',              // Unique token identifier (for revocation)
  iat: 1699999999,
  exp: 1702591999
}
```

## API Endpoints

### 1. Generate Tokens

**Endpoint:** `POST /rbac/auth/token`

**Request:**

```json
{
  "principalType": "user",
  "principalId": "usr_123456",
  "scopeChain": [
    { "scopeType": "location", "scopeId": "loc_123" },
    { "scopeType": "global" }
  ],
  "metadata": {
    "locationName": "Dallas Office"
  }
}
```

**Response:**

```json
{
  "accessToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "refreshToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "expiresIn": 1800,
  "refreshExpiresIn": 2592000,
  "tokenType": "Bearer"
}
```

### 2. Verify Token

**Endpoint:** `POST /rbac/auth/verify`

**Request:**

```json
{
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
}
```

**Response (Valid Token):**

```json
{
  "valid": true,
  "principalType": "user",
  "principalId": "usr_123456",
  "permissions": [
    "module:payments.permission:invoices.view",
    "module:payments.permission:invoices.create"
  ],
  "scopeChain": [...],
  "metadata": {...},
  "exp": 1700001799,
  "iat": 1699999999
}
```

**Response (Invalid Token):**

```json
{
  "valid": false,
  "error": "Token expired"
}
```

### 3. Verify from Header

**Endpoint:** `POST /rbac/auth/verify-header`

**Headers:**

```
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

**Response:** Same as verify token

### 4. Refresh Token

**Endpoint:** `POST /rbac/auth/refresh`

**Request:**

```json
{
  "refreshToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
}
```

**Response:**

```json
{
  "accessToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "expiresIn": 1800,
  "tokenType": "Bearer"
}
```

### 5. Revoke Token

**Endpoint:** `DELETE /rbac/auth/revoke`

**Request:**

```json
{
  "refreshToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
}
```

**Response:**

```json
{
  "message": "Token revoked"
}
```

### 6. Revoke All Tokens

**Endpoint:** `POST /rbac/auth/revoke-all`

**Request:**

```json
{
  "principalType": "user",
  "principalId": "usr_123456"
}
```

**Response:**

```json
{
  "message": "All tokens revoked for principal"
}
```

## Security Considerations

### Token Storage

**Client-Side Storage Options:**

1. **Memory (Recommended for Web Apps)**

   ```typescript
   // Store in application state (Redux, Context, etc.)
   const [accessToken, setAccessToken] = useState<string | null>(null)
   const [refreshToken, setRefreshToken] = useState<string | null>(null)
   ```

2. **LocalStorage (Less Secure)**

   ```typescript
   localStorage.setItem('accessToken', token)
   localStorage.setItem('refreshToken', refreshToken)
   ```

3. **Secure Cookie (Best for Server-Side)**
   ```typescript
   // Set httpOnly, secure cookies on the server
   res.cookie('accessToken', token, {
     httpOnly: true,
     secure: true,
     sameSite: 'strict',
     maxAge: 1800000,
   })
   ```

### Environment Variables

**Required Configuration:**

```bash
# .env file
JWT_SECRET=your-256-bit-secret-key-here
JWT_REFRESH_SECRET=your-256-bit-refresh-secret-key-here
```

**Generate secure secrets:**

```bash
# Generate a secure random secret
node -e "console.log(require('crypto').randomBytes(64).toString('hex'))"
```

### Token Rotation

Implement token rotation for enhanced security:

```typescript
// Automatically refresh token before expiry
setInterval(async () => {
  const token = getAccessToken()
  const { exp } = jwt.decode(token)
  const timeUntilExpiry = exp * 1000 - Date.now()

  // Refresh 5 minutes before expiry
  if (timeUntilExpiry < 5 * 60 * 1000) {
    await refreshAccessToken()
  }
}, 60000) // Check every minute
```

## Implementation Examples

### Backend: Protect Routes with JWT

```typescript
import { Injectable, CanActivate, ExecutionContext } from '@nestjs/common'
import { RbacAuthService } from './rbac-auth.service'

@Injectable()
export class JwtAuthGuard implements CanActivate {
  constructor(private authService: RbacAuthService) {}

  async canActivate(context: ExecutionContext): Promise<boolean> {
    const request = context.switchToHttp().getRequest()
    const authHeader = request.headers.authorization

    const token = this.authService.extractTokenFromHeader(authHeader)
    if (!token) {
      return false
    }

    const verification = await this.authService.verifyToken(token)
    if (!verification.valid) {
      return false
    }

    // Attach user info to request
    request.user = {
      principalType: verification.principalType,
      principalId: verification.principalId,
      permissions: verification.permissions,
      scopeChain: verification.scopeChain,
    }

    return true
  }
}

// Use the guard
@Controller('invoices')
@UseGuards(JwtAuthGuard)
export class InvoicesController {
  @Get()
  async list(@Request() req) {
    // Access user info from req.user
    const { principalId, permissions } = req.user

    // Check specific permission
    if (!permissions.includes('module:payments.permission:invoices.view')) {
      throw new ForbiddenException()
    }

    return this.invoicesService.findAll()
  }
}
```

### Frontend: Token Management (React)

```typescript
// hooks/useAuth.ts
import { useState, useEffect } from 'react'

interface AuthTokens {
  accessToken: string | null
  refreshToken: string | null
}

export function useAuth() {
  const [tokens, setTokens] = useState<AuthTokens>({
    accessToken: null,
    refreshToken: null,
  })

  // Login function
  const login = async (userId: string, locationId: string) => {
    const response = await fetch('/rbac/auth/token', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        principalType: 'user',
        principalId: userId,
        scopeChain: [
          { scopeType: 'location', scopeId: locationId },
          { scopeType: 'global' },
        ],
      }),
    })

    const data = await response.json()
    setTokens({
      accessToken: data.accessToken,
      refreshToken: data.refreshToken,
    })

    return data
  }

  // Refresh token function
  const refreshToken = async () => {
    if (!tokens.refreshToken) {
      throw new Error('No refresh token available')
    }

    const response = await fetch('/rbac/auth/refresh', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        refreshToken: tokens.refreshToken,
      }),
    })

    const data = await response.json()
    setTokens((prev) => ({
      ...prev,
      accessToken: data.accessToken,
    }))

    return data
  }

  // Logout function
  const logout = async () => {
    if (tokens.refreshToken) {
      await fetch('/rbac/auth/revoke', {
        method: 'DELETE',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          refreshToken: tokens.refreshToken,
        }),
      })
    }

    setTokens({
      accessToken: null,
      refreshToken: null,
    })
  }

  // Auto-refresh token
  useEffect(() => {
    if (!tokens.accessToken) return

    // Decode token to get expiry
    const payload = JSON.parse(atob(tokens.accessToken.split('.')[1]))
    const expiryTime = payload.exp * 1000
    const refreshTime = expiryTime - 5 * 60 * 1000 // 5 min before expiry

    const timeoutId = setTimeout(() => {
      refreshToken().catch((err) => {
        console.error('Failed to refresh token', err)
        logout()
      })
    }, refreshTime - Date.now())

    return () => clearTimeout(timeoutId)
  }, [tokens.accessToken])

  return {
    tokens,
    login,
    logout,
    refreshToken,
  }
}
```

### Frontend: API Client with Token

```typescript
// api/client.ts
import { useAuth } from '../hooks/useAuth'

class ApiClient {
  private baseUrl = '/api'
  private getAccessToken: () => string | null

  constructor(getAccessToken: () => string | null) {
    this.getAccessToken = getAccessToken
  }

  async request(endpoint: string, options: RequestInit = {}) {
    const token = this.getAccessToken()

    const headers = {
      'Content-Type': 'application/json',
      ...(token && { Authorization: `Bearer ${token}` }),
      ...options.headers,
    }

    const response = await fetch(`${this.baseUrl}${endpoint}`, {
      ...options,
      headers,
    })

    if (response.status === 401) {
      // Token expired, redirect to login
      window.location.href = '/login'
      throw new Error('Unauthorized')
    }

    return response.json()
  }

  get(endpoint: string) {
    return this.request(endpoint, { method: 'GET' })
  }

  post(endpoint: string, data: any) {
    return this.request(endpoint, {
      method: 'POST',
      body: JSON.stringify(data),
    })
  }

  put(endpoint: string, data: any) {
    return this.request(endpoint, {
      method: 'PUT',
      body: JSON.stringify(data),
    })
  }

  delete(endpoint: string) {
    return this.request(endpoint, { method: 'DELETE' })
  }
}

// Usage in a component
function InvoiceList() {
  const { tokens } = useAuth()
  const api = new ApiClient(() => tokens.accessToken)

  const fetchInvoices = async () => {
    const invoices = await api.get('/invoices')
    return invoices
  }

  // ...
}
```

### Permission-Based Rendering

```typescript
// hooks/usePermission.ts
import { useAuth } from './useAuth'
import jwt_decode from 'jwt-decode'

export function usePermissions() {
  const { tokens } = useAuth()

  const getPermissions = (): string[] => {
    if (!tokens.accessToken) return []

    try {
      const payload = jwt_decode<any>(tokens.accessToken)
      return payload.permissions || []
    } catch {
      return []
    }
  }

  const hasPermission = (permission: string): boolean => {
    return getPermissions().includes(permission)
  }

  const hasAnyPermission = (permissions: string[]): boolean => {
    const userPermissions = getPermissions()
    return permissions.some((p) => userPermissions.includes(p))
  }

  const hasAllPermissions = (permissions: string[]): boolean => {
    const userPermissions = getPermissions()
    return permissions.every((p) => userPermissions.includes(p))
  }

  return {
    permissions: getPermissions(),
    hasPermission,
    hasAnyPermission,
    hasAllPermissions,
  }
}

// Usage in component
function InvoiceActions() {
  const { hasPermission } = usePermissions()

  return (
    <div>
      {hasPermission('module:payments.permission:invoices.create') && (
        <button onClick={createInvoice}>Create Invoice</button>
      )}
      {hasPermission('module:payments.permission:invoices.delete') && (
        <button onClick={deleteInvoice}>Delete Invoice</button>
      )}
    </div>
  )
}
```

## Error Handling

### Common Errors and Solutions

| Error                                     | Cause                    | Solution                  |
| ----------------------------------------- | ------------------------ | ------------------------- |
| `Invalid token`                           | Malformed JWT            | Check token format        |
| `Token expired`                           | Access token past expiry | Use refresh token         |
| `Invalid token signature`                 | Wrong JWT secret         | Verify JWT_SECRET env var |
| `Refresh token has been revoked`          | Token was revoked        | Re-authenticate user      |
| `Missing or invalid Authorization header` | Wrong header format      | Use `Bearer <token>`      |

### Error Response Format

```json
{
  "statusCode": 401,
  "message": "Token expired",
  "error": "Unauthorized"
}
```

## Performance Considerations

### Token Size

- Access tokens contain all permissions (can be large for users with many permissions)
- Consider pagination or lazy loading for users with 100+ permissions
- Monitor token size: typical range 1-10KB

### Caching

Refresh tokens are cached in Redis for validation:

- **Cache Key:** `rbac:refresh-token:{principalType}:{principalId}:{tokenId}`
- **TTL:** 30 days (same as token expiry)
- **Purpose:** Quick validation and revocation

### Token Verification Performance

- JWT verification is CPU-intensive (cryptographic operations)
- Consider implementing a verification cache for frequently accessed tokens
- Cache verification results for 1-2 minutes

```typescript
// Optional: Cache token verification results
async function verifyTokenCached(token: string) {
  const cacheKey = `token-verify:${hash(token)}`

  const cached = await redis.get(cacheKey)
  if (cached) {
    return JSON.parse(cached)
  }

  const result = await authService.verifyToken(token)

  if (result.valid) {
    await redis.setex(cacheKey, 120, JSON.stringify(result)) // 2 min cache
  }

  return result
}
```

## Testing

### Unit Tests

```typescript
describe('RbacAuthService', () => {
  it('should generate valid tokens', async () => {
    const dto = {
      principalType: 'user',
      principalId: 'usr_test',
      scopeChain: [{ scopeType: 'global' }]
    }

    const tokens = await authService.generateTokens(dto)

    expect(tokens.accessToken).toBeDefined()
    expect(tokens.refreshToken).toBeDefined()
    expect(tokens.expiresIn).toBe(1800)
  })

  it('should verify valid token', async () => {
    const tokens = await authService.generateTokens({...})
    const result = await authService.verifyToken(tokens.accessToken)

    expect(result.valid).toBe(true)
    expect(result.principalId).toBe('usr_test')
  })

  it('should reject expired token', async () => {
    // Create expired token
    const expiredToken = jwt.sign({...}, secret, { expiresIn: '-1s' })

    const result = await authService.verifyToken(expiredToken)

    expect(result.valid).toBe(false)
    expect(result.error).toBe('Token expired')
  })
})
```

## Monitoring and Observability

### Metrics to Track

1. **Token Generation Rate**

   - Track tokens/second
   - Alert on unusual spikes

2. **Token Verification Failures**

   - Monitor expired token rate
   - Track invalid signature attempts

3. **Refresh Token Usage**

   - Track refresh frequency per user
   - Identify unusual patterns

4. **Token Revocation Rate**
   - Monitor revocation events
   - Alert on mass revocations

### Logging

```typescript
// Token generation
log.info('JWT tokens generated', {
  principalType,
  principalId,
  permissionCount,
  scopeChainLength,
})

// Token verification failure
log.warn('Token verification failed', {
  error: error.message,
  principalId,
})

// Token refresh
log.info('Access token refreshed', {
  principalType,
  principalId,
})

// Token revocation
log.info('Refresh token revoked', {
  principalType,
  principalId,
  tokenId,
})
```

## Migration from Session-Based Auth

### Step-by-Step Migration

1. **Deploy JWT system alongside existing auth**
2. **Dual authentication mode:** Accept both session and JWT
3. **Gradually migrate clients to JWT**
4. **Deprecate session auth**
5. **Remove session auth code**

### Dual Auth Example

```typescript
@Injectable()
export class DualAuthGuard implements CanActivate {
  async canActivate(context: ExecutionContext): Promise<boolean> {
    const request = context.switchToHttp().getRequest()

    // Try JWT first
    const token = this.extractToken(request)
    if (token) {
      const result = await this.jwtAuth(token)
      if (result) return true
    }

    // Fallback to session
    return this.sessionAuth(request)
  }
}
```

## FAQ

**Q: Can I use the same token across multiple devices?**
A: Yes, but each device should have its own refresh token for better security and tracking.

**Q: What happens if JWT_SECRET changes?**
A: All existing tokens become invalid. Users must re-authenticate.

**Q: Can I customize token expiry times?**
A: Yes, modify `ACCESS_TOKEN_EXPIRY` and `REFRESH_TOKEN_EXPIRY` in `RbacAuthService`.

**Q: How do I handle token theft?**
A: Implement token revocation, monitor for suspicious patterns, use short-lived access tokens.

**Q: Should I store tokens in localStorage or cookies?**
A: Cookies with httpOnly flag are more secure for web apps. Use memory for SPAs.

---

## Additional Resources

- [JWT.io](https://jwt.io/) - JWT decoder and debugger
- [OWASP JWT Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/JSON_Web_Token_for_Java_Cheat_Sheet.html)
- Implementation Guide: `IMPLEMENTATION_GUIDE.md`
- Quick Start: `QUICK_START_GUIDE.md`
