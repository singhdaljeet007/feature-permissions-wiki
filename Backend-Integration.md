# 🔧 Backend Integration

**Last Updated:** October 13, 2025
**Owner:** Daljeet Singh
**Status:** 🟢 Complete

---

## Overview

This guide covers backend integration patterns for the Feature Permissions Framework using NestJS, including guards, decorators, middleware, and service injection.

### What You'll Learn

- ✅ NestJS guards for route protection
- ✅ Custom decorators for permission checks
- ✅ Middleware for JWT verification
- ✅ Service injection and usage
- ✅ Error handling patterns

---

## Table of Contents

1. [Module Setup](#module-setup)
2. [Guards](#guards)
3. [Decorators](#decorators)
4. [Service Usage](#service-usage)
5. [Middleware](#middleware)
6. [Error Handling](#error-handling)

---

## Module Setup

### Install RBAC Module

```typescript
// app.module.ts
import { Module } from '@nestjs/common';
import { RbacModule } from './rbac/rbac.module';
import { ConfigModule } from '@nestjs/config';

@Module({
  imports: [
    ConfigModule.forRoot(),
    RbacModule.forRoot({
      jwtSecret: process.env.JWT_ACCESS_SECRET,
      jwtRefreshSecret: process.env.JWT_REFRESH_SECRET,
      accessTokenExpiry: '30m',
      refreshTokenExpiry: '30d',
      redis: {
        host: process.env.REDIS_HOST,
        port: parseInt(process.env.REDIS_PORT, 10),
      },
      firestore: {
        projectId: process.env.FIRESTORE_PROJECT_ID,
      },
    }),
    // Your other modules
  ],
})
export class AppModule {}
```

### Environment Variables

```bash
# .env
JWT_ACCESS_SECRET=your_64_byte_hex_secret_here
JWT_REFRESH_SECRET=your_64_byte_refresh_secret_here
ACCESS_TOKEN_EXPIRY=30m
REFRESH_TOKEN_EXPIRY=30d

REDIS_HOST=localhost
REDIS_PORT=6379

FIRESTORE_PROJECT_ID=your-gcp-project-id
```

---

## Guards

### RbacGuard - Route Protection

```typescript
// rbac/guards/rbac.guard.ts
import {
  Injectable,
  CanActivate,
  ExecutionContext,
  ForbiddenException,
  UnauthorizedException,
} from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import { RbacService } from '../rbac.service';
import { REQUIRE_PERMISSION_KEY } from '../decorators/require-permission.decorator';
import { JwtService } from '@nestjs/jwt';

@Injectable()
export class RbacGuard implements CanActivate {
  constructor(
    private reflector: Reflector,
    private rbacService: RbacService,
    private jwtService: JwtService,
  ) {}

  async canActivate(context: ExecutionContext): Promise<boolean> {
    const request = context.switchToHttp().getRequest();
    
    // 1. Extract and verify JWT token
    const token = this.extractTokenFromHeader(request);
    if (!token) {
      throw new UnauthorizedException('No authentication token provided');
    }

    let payload: any;
    try {
      payload = await this.jwtService.verifyAsync(token);
    } catch (error) {
      throw new UnauthorizedException('Invalid or expired token');
    }

    // 2. Attach user info to request
    request.user = {
      principalType: payload.principalType,
      principalId: payload.principalId,
      scopeChain: payload.scopeChain,
      permissions: payload.permissions,
    };

    // 3. Get required permission from decorator
    const requiredPermission = this.reflector.getAllAndOverride<string>(
      REQUIRE_PERMISSION_KEY,
      [context.getHandler(), context.getClass()],
    );

    // If no permission required, allow access (authenticated only)
    if (!requiredPermission) {
      return true;
    }

    // 4. Check if user has required permission
    const hasPermission = await this.rbacService.checkAccess({
      principalType: request.user.principalType,
      principalId: request.user.principalId,
      scopeChain: request.user.scopeChain,
      resource: requiredPermission,
    });

    if (!hasPermission.allow) {
      throw new ForbiddenException(
        `Insufficient permissions. Required: ${requiredPermission}`,
      );
    }

    return true;
  }

  private extractTokenFromHeader(request: any): string | undefined {
    const [type, token] = request.headers.authorization?.split(' ') ?? [];
    return type === 'Bearer' ? token : undefined;
  }
}
```

### Usage in Controllers

```typescript
// controllers/invoice.controller.ts
import { Controller, Get, Post, Body, UseGuards } from '@nestjs/common';
import { RbacGuard } from '../rbac/guards/rbac.guard';
import { RequirePermission } from '../rbac/decorators/require-permission.decorator';
import { InvoiceService } from './invoice.service';

@Controller('invoices')
@UseGuards(RbacGuard)
export class InvoiceController {
  constructor(private invoiceService: InvoiceService) {}

  @Get()
  @RequirePermission('category:payments.module:invoice.feature:invoice.permission:view')
  async findAll() {
    return this.invoiceService.findAll();
  }

  @Post()
  @RequirePermission('category:payments.module:invoice.feature:invoice.permission:create')
  async create(@Body() createInvoiceDto: CreateInvoiceDto) {
    return this.invoiceService.create(createInvoiceDto);
  }

  @Put(':id')
  @RequirePermission('category:payments.module:invoice.feature:invoice.permission:edit')
  async update(@Param('id') id: string, @Body() updateInvoiceDto: UpdateInvoiceDto) {
    return this.invoiceService.update(id, updateInvoiceDto);
  }

  @Delete(':id')
  @RequirePermission('category:payments.module:invoice.feature:invoice.permission:delete')
  async delete(@Param('id') id: string) {
    return this.invoiceService.delete(id);
  }
}
```

---

## Decorators

### @RequirePermission Decorator

```typescript
// rbac/decorators/require-permission.decorator.ts
import { SetMetadata } from '@nestjs/common';

export const REQUIRE_PERMISSION_KEY = 'requirePermission';

/**
 * Decorator to require a specific permission for a route
 * @param permission - Permission token or component ID
 */
export const RequirePermission = (permission: string) =>
  SetMetadata(REQUIRE_PERMISSION_KEY, permission);
```

### @CurrentUser Decorator

```typescript
// rbac/decorators/current-user.decorator.ts
import { createParamDecorator, ExecutionContext } from '@nestjs/common';

export interface CurrentUserData {
  principalType: string;
  principalId: string;
  scopeChain: Array<{ scopeType: string; scopeId?: string }>;
  permissions: string[];
}

/**
 * Decorator to inject current authenticated user into route handler
 */
export const CurrentUser = createParamDecorator(
  (data: unknown, ctx: ExecutionContext): CurrentUserData => {
    const request = ctx.switchToHttp().getRequest();
    return request.user;
  },
);
```

### Usage with @CurrentUser

```typescript
// controllers/profile.controller.ts
import { Controller, Get } from '@nestjs/common';
import { CurrentUser, CurrentUserData } from '../rbac/decorators/current-user.decorator';

@Controller('profile')
export class ProfileController {
  @Get()
  async getProfile(@CurrentUser() user: CurrentUserData) {
    return {
      principalId: user.principalId,
      principalType: user.principalType,
      scopeChain: user.scopeChain,
      permissions: user.permissions,
    };
  }
}
```

### @RequireAnyPermission Decorator

```typescript
// rbac/decorators/require-any-permission.decorator.ts
import { SetMetadata } from '@nestjs/common';

export const REQUIRE_ANY_PERMISSION_KEY = 'requireAnyPermission';

/**
 * Decorator to require ANY of the specified permissions
 * @param permissions - Array of permission tokens
 */
export const RequireAnyPermission = (...permissions: string[]) =>
  SetMetadata(REQUIRE_ANY_PERMISSION_KEY, permissions);
```

### Enhanced Guard for Multiple Permissions

```typescript
// rbac/guards/rbac.guard.ts (enhanced)
import { REQUIRE_ANY_PERMISSION_KEY } from '../decorators/require-any-permission.decorator';

@Injectable()
export class RbacGuard implements CanActivate {
  // ... existing code ...

  async canActivate(context: ExecutionContext): Promise<boolean> {
    // ... existing authentication code ...

    // Check for single permission requirement
    const requiredPermission = this.reflector.getAllAndOverride<string>(
      REQUIRE_PERMISSION_KEY,
      [context.getHandler(), context.getClass()],
    );

    // Check for "any" permission requirement
    const requiredAnyPermissions = this.reflector.getAllAndOverride<string[]>(
      REQUIRE_ANY_PERMISSION_KEY,
      [context.getHandler(), context.getClass()],
    );

    if (requiredPermission) {
      return this.checkSinglePermission(request, requiredPermission);
    }

    if (requiredAnyPermissions && requiredAnyPermissions.length > 0) {
      return this.checkAnyPermission(request, requiredAnyPermissions);
    }

    return true; // No permission requirement
  }

  private async checkSinglePermission(request: any, permission: string): Promise<boolean> {
    const result = await this.rbacService.checkAccess({
      principalType: request.user.principalType,
      principalId: request.user.principalId,
      scopeChain: request.user.scopeChain,
      resource: permission,
    });

    if (!result.allow) {
      throw new ForbiddenException(`Insufficient permissions. Required: ${permission}`);
    }

    return true;
  }

  private async checkAnyPermission(request: any, permissions: string[]): Promise<boolean> {
    const results = await this.rbacService.checkAccessBulk({
      principalType: request.user.principalType,
      principalId: request.user.principalId,
      scopeChain: request.user.scopeChain,
      resources: permissions,
    });

    const hasAny = Object.values(results.results).some((result) => result.allow);

    if (!hasAny) {
      throw new ForbiddenException(
        `Insufficient permissions. Required any of: ${permissions.join(', ')}`,
      );
    }

    return true;
  }
}
```

### Usage with @RequireAnyPermission

```typescript
@Put(':id')
@RequireAnyPermission(
  'category:payments.module:invoice.feature:invoice.permission:edit',
  'category:payments.module:invoice.feature:invoice.permission:manage',
)
async update(@Param('id') id: string, @Body() dto: UpdateInvoiceDto) {
  return this.invoiceService.update(id, dto);
}
```

---

## Service Usage

### Inject RbacService

```typescript
// services/invoice.service.ts
import { Injectable, ForbiddenException } from '@nestjs/common';
import { RbacService } from '../rbac/rbac.service';

@Injectable()
export class InvoiceService {
  constructor(private rbacService: RbacService) {}

  async sendInvoice(userId: string, invoiceId: string, locationId: string) {
    // Check permission programmatically
    const hasPermission = await this.rbacService.checkAccess({
      principalType: 'user',
      principalId: userId,
      scopeChain: [
        { scopeType: 'location', scopeId: locationId },
        { scopeType: 'global' },
      ],
      resource: 'category:payments.module:invoice.feature:invoice.permission:send',
    });

    if (!hasPermission.allow) {
      throw new ForbiddenException('You do not have permission to send invoices');
    }

    // Proceed with sending invoice
    await this.emailService.sendInvoice(invoiceId);
    return { success: true };
  }

  async bulkDelete(userId: string, invoiceIds: string[], locationId: string) {
    // Check multiple permissions
    const results = await this.rbacService.checkAccessBulk({
      principalType: 'user',
      principalId: userId,
      scopeChain: [{ scopeType: 'location', scopeId: locationId }],
      resources: [
        'category:payments.module:invoice.feature:invoice.permission:delete',
        'category:payments.module:invoice.feature:invoice.permission:manage',
      ],
    });

    const canDelete = Object.values(results.results).some((r) => r.allow);

    if (!canDelete) {
      throw new ForbiddenException('Insufficient permissions for bulk delete');
    }

    // Proceed with deletion
    await this.invoiceRepository.deleteMany(invoiceIds);
    return { deleted: invoiceIds.length };
  }
}
```

### Role Management Service

```typescript
// services/role-management.service.ts
import { Injectable } from '@nestjs/common';
import { RbacService } from '../rbac/rbac.service';

@Injectable()
export class RoleManagementService {
  constructor(private rbacService: RbacService) {}

  async setupUserRoles(userId: string, locationId: string, roleName: string) {
    // Grant role to user at location scope
    await this.rbacService.grantRole({
      principalType: 'user',
      principalId: userId,
      scopeType: 'location',
      scopeId: locationId,
      roleId: roleName,
    });
  }

  async getUserPermissions(userId: string, locationId: string) {
    // Get all permissions for user at location
    const permissions = await this.rbacService.getAllPermissionsForPrincipal(
      'user',
      userId,
      'location',
      locationId,
    );

    return {
      tokens: permissions.tokens,
      roles: permissions.roles,
      breakdown: permissions.breakdown,
    };
  }

  async removeUserRole(userId: string, locationId: string, roleId: string) {
    // Revoke role from user
    await this.rbacService.revokeRole({
      principalType: 'user',
      principalId: userId,
      scopeType: 'location',
      scopeId: locationId,
      roleId,
    });
  }
}
```

---

## Middleware

### JWT Verification Middleware

```typescript
// middleware/jwt-verification.middleware.ts
import { Injectable, NestMiddleware, UnauthorizedException } from '@nestjs/common';
import { Request, Response, NextFunction } from 'express';
import { JwtService } from '@nestjs/jwt';

@Injectable()
export class JwtVerificationMiddleware implements NestMiddleware {
  constructor(private jwtService: JwtService) {}

  async use(req: Request, res: Response, next: NextFunction) {
    const token = this.extractToken(req);

    if (!token) {
      throw new UnauthorizedException('No authentication token provided');
    }

    try {
      const payload = await this.jwtService.verifyAsync(token);
      
      // Attach user to request
      (req as any).user = {
        principalType: payload.principalType,
        principalId: payload.principalId,
        scopeChain: payload.scopeChain,
        permissions: payload.permissions,
      };

      next();
    } catch (error) {
      throw new UnauthorizedException('Invalid or expired token');
    }
  }

  private extractToken(req: Request): string | undefined {
    const authHeader = req.headers.authorization;
    if (!authHeader) return undefined;

    const [type, token] = authHeader.split(' ');
    return type === 'Bearer' ? token : undefined;
  }
}
```

### Register Middleware

```typescript
// app.module.ts
import { Module, MiddlewareConsumer, RequestMethod } from '@nestjs/common';
import { JwtVerificationMiddleware } from './middleware/jwt-verification.middleware';

@Module({
  // ...
})
export class AppModule {
  configure(consumer: MiddlewareConsumer) {
    consumer
      .apply(JwtVerificationMiddleware)
      .exclude(
        { path: 'rbac/auth/token', method: RequestMethod.POST },
        { path: 'rbac/auth/refresh', method: RequestMethod.POST },
        { path: 'health', method: RequestMethod.GET },
      )
      .forRoutes('*'); // Apply to all routes except excluded
  }
}
```

---

## Error Handling

### Exception Filter

```typescript
// filters/rbac-exception.filter.ts
import {
  ExceptionFilter,
  Catch,
  ArgumentsHost,
  ForbiddenException,
  UnauthorizedException,
  HttpStatus,
} from '@nestjs/common';
import { Response } from 'express';

@Catch(ForbiddenException, UnauthorizedException)
export class RbacExceptionFilter implements ExceptionFilter {
  catch(exception: ForbiddenException | UnauthorizedException, host: ArgumentsHost) {
    const ctx = host.switchToHttp();
    const response = ctx.getResponse<Response>();
    const request = ctx.getRequest();

    const status =
      exception instanceof ForbiddenException
        ? HttpStatus.FORBIDDEN
        : HttpStatus.UNAUTHORIZED;

    const errorResponse = {
      statusCode: status,
      timestamp: new Date().toISOString(),
      path: request.url,
      method: request.method,
      message: exception.message,
      error: exception instanceof ForbiddenException ? 'Forbidden' : 'Unauthorized',
    };

    // Log for monitoring
    console.error('RBAC Error:', {
      ...errorResponse,
      user: request.user?.principalId,
    });

    response.status(status).json(errorResponse);
  }
}
```

### Apply Filter Globally

```typescript
// main.ts
import { NestFactory } from '@nestjs/core';
import { AppModule } from './app.module';
import { RbacExceptionFilter } from './filters/rbac-exception.filter';

async function bootstrap() {
  const app = await NestFactory.create(AppModule);
  
  app.useGlobalFilters(new RbacExceptionFilter());
  
  await app.listen(3000);
}
bootstrap();
```

---

## Testing

### Unit Tests

```typescript
// invoice.controller.spec.ts
import { Test, TestingModule } from '@nestjs/testing';
import { InvoiceController } from './invoice.controller';
import { RbacService } from '../rbac/rbac.service';
import { ForbiddenException } from '@nestjs/common';

describe('InvoiceController', () => {
  let controller: InvoiceController;
  let rbacService: RbacService;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      controllers: [InvoiceController],
      providers: [
        {
          provide: RbacService,
          useValue: {
            checkAccess: jest.fn(),
          },
        },
      ],
    }).compile();

    controller = module.get<InvoiceController>(InvoiceController);
    rbacService = module.get<RbacService>(RbacService);
  });

  describe('findAll', () => {
    it('should return invoices when user has permission', async () => {
      jest.spyOn(rbacService, 'checkAccess').mockResolvedValue({
        allow: true,
        matched: ['category:payments.module:invoice.feature:invoice.permission:view'],
      });

      const result = await controller.findAll();
      expect(result).toBeDefined();
    });

    it('should throw ForbiddenException when user lacks permission', async () => {
      jest.spyOn(rbacService, 'checkAccess').mockResolvedValue({
        allow: false,
        matched: [],
      });

      await expect(controller.findAll()).rejects.toThrow(ForbiddenException);
    });
  });
});
```

### E2E Tests

```typescript
// invoice.e2e-spec.ts
import { Test, TestingModule } from '@nestjs/testing';
import { INestApplication } from '@nestjs/common';
import * as request from 'supertest';
import { AppModule } from '../src/app.module';

describe('InvoiceController (e2e)', () => {
  let app: INestApplication;
  let accessToken: string;

  beforeAll(async () => {
    const moduleFixture: TestingModule = await Test.createTestingModule({
      imports: [AppModule],
    }).compile();

    app = moduleFixture.createNestApplication();
    await app.init();

    // Login to get access token
    const loginResponse = await request(app.getHttpServer())
      .post('/rbac/auth/token')
      .send({
        principalType: 'user',
        principalId: 'test_user_123',
        scopeChain: [{ scopeType: 'global' }],
      });

    accessToken = loginResponse.body.accessToken;
  });

  it('/invoices (GET) - should return invoices with valid token', () => {
    return request(app.getHttpServer())
      .get('/invoices')
      .set('Authorization', `Bearer ${accessToken}`)
      .expect(200);
  });

  it('/invoices (GET) - should return 401 without token', () => {
    return request(app.getHttpServer())
      .get('/invoices')
      .expect(401);
  });

  afterAll(async () => {
    await app.close();
  });
});
```

---

## Best Practices

### 1. Use Guards for Route Protection

```typescript
// ✅ Good: Declarative, clean
@UseGuards(RbacGuard)
@RequirePermission('category:payments.module:invoice.feature:invoice.permission:view')
@Get()
async findAll() {
  return this.invoiceService.findAll();
}

// ❌ Bad: Manual permission check in every route
@Get()
async findAll(@CurrentUser() user: CurrentUserData) {
  const hasPermission = await this.checkPermission(user);
  if (!hasPermission) throw new ForbiddenException();
  return this.invoiceService.findAll();
}
```

### 2. Handle Errors Gracefully

```typescript
// ✅ Good: Specific error messages
if (!result.allow) {
  throw new ForbiddenException(
    `Insufficient permissions. Required: ${permission}`,
  );
}

// ❌ Bad: Generic error
if (!result.allow) {
  throw new ForbiddenException('Access denied');
}
```

### 3. Cache Permission Checks

```typescript
// Service-level caching (5 minutes)
private permissionCache = new Map<string, { result: boolean; expiry: number }>();

async checkAccessCached(userId: string, permission: string): Promise<boolean> {
  const cacheKey = `${userId}:${permission}`;
  const cached = this.permissionCache.get(cacheKey);
  
  if (cached && Date.now() < cached.expiry) {
    return cached.result;
  }

  const result = await this.rbacService.checkAccess({...});
  
  this.permissionCache.set(cacheKey, {
    result: result.allow,
    expiry: Date.now() + 5 * 60 * 1000,
  });

  return result.allow;
}
```

### 4. Use Bulk Checks for Performance

```typescript
// ✅ Good: Single bulk request
const resources = ['btn.create', 'btn.edit', 'btn.delete'];
const results = await this.rbacService.checkAccessBulk({
  principalType: 'user',
  principalId: userId,
  scopeChain,
  resources,
});

// ❌ Bad: Multiple individual requests
for (const resource of resources) {
  await this.rbacService.checkAccess({...});
}
```

---

## Next Steps

- **Frontend:** [[Frontend Integration]] - Vue3 components
- **Dynamic UI:** [[Dynamic UI Components]] - Navigation rendering
- **Use Cases:** [[Use Cases]] - Real-world patterns
- **API Reference:** [[API Reference]] - Complete endpoint documentation

---

## 💡 Key Takeaways

> **Guards are your friend:** Use NestJS guards for declarative, clean route protection.

> **Inject RbacService:** Use dependency injection for programmatic permission checks in services.

> **Cache when possible:** Implement service-level caching to reduce database queries.

> **Test thoroughly:** Write unit and E2E tests for permission-protected routes.

---

_Last Updated: October 13, 2025_
_Maintained by: Daljeet Singh_

