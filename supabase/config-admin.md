# Admin Dashboard - Supabase Configuration

## Setup Instructions

### 1. Environment Variables

Create a `.env.local` file in the admin dashboard directory:

```env
# .env.local - Keep this file OUT of git!
NEXT_PUBLIC_SUPABASE_URL=https://your-project-ref.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=your-anon-public-key
SUPABASE_SERVICE_ROLE_KEY=your-service-role-key-secret
```

**Important:**
- `NEXT_PUBLIC_SUPABASE_URL` and `NEXT_PUBLIC_SUPABASE_ANON_KEY` - Safe to commit to frontend
- `SUPABASE_SERVICE_ROLE_KEY` - **Never** commit to frontend! Use only on server-side

### 2. Install Supabase JS Client

```powershell
cd webnexa-admin
pnpm add @supabase/supabase-js
```

### 3. Create Supabase Client

Create: `webnexa-admin/src/lib/supabase.ts`

```typescript
import { createClient, SupabaseClient } from '@supabase/supabase-js';

// Public client - uses anon key (safe for browser)
export const supabase = createClient(
  process.env.NEXT_PUBLIC_SUPABASE_URL!,
  process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!
);

// Admin client - uses service role key (server-side only)
export const supabaseAdmin = createClient(
  process.env.NEXT_PUBLIC_SUPABASE_URL!,
  process.env.SUPABASE_SERVICE_ROLE_KEY!
);
```

### 4. Admin Authentication Middleware

Create: `webnexa-admin/src/middleware/auth.ts`

```typescript
import { NextResponse } from 'next/server';
import type { NextRequest } from 'next/server';
import { supabaseAdmin } from '@/lib/supabase';

export async function middleware(request: NextRequest) {
  const path = request.nextUrl.pathname;
  
  // Protect admin routes
  if (path.startsWith('/admin')) {
    // Get the authorization header
    const authHeader = request.headers.get('authorization');
    
    if (!authHeader?.startsWith('Bearer ')) {
      // No token - redirect to login
      const url = request.nextUrl.clone();
      url.pathname = '/admin/login';
      return NextResponse.redirect(url);
    }
    
    const token = authHeader.replace('Bearer ', '');
    
    // Verify the token with service role key
    const { data, error } = await supabaseAdmin.auth.getUser(token);
    
    if (error || !data.user) {
      // Invalid token - redirect to login
      const url = request.nextUrl.clone();
      url.pathname = '/admin/login';
      return NextResponse.redirect(url);
    }
    
    // Check if user is admin
    const { data: profile } = await supabaseAdmin
      .from('organization_members')
      .select('role')
      .eq('user_id', data.user.id)
      .single();
    
    if (profile?.role !== 'admin') {
      // Not an admin - show access denied
      return new NextResponse('Access Denied', { status: 403 });
    }
  }
  
  // Continue request
  return NextResponse.next();
}

// Configure which routes to run middleware on
export const config = {
  matcher: ['/admin/:path*'],
};
```

### 4. Next.js Middleware Setup

Add to `webnexa-admin/src/middleware.ts`:

```typescript
import { middleware } from './src/middleware/auth';

export const config = {
  matcher: [
    '/admin/:path*',
    '/api/:path*', // Also protect API routes
  ],
};

export middleware;
```

### 5. Supabase Admin API Routes

Create: `webnexa-admin/src/pages/api/auth/[...supabase].ts`

```typescript
import type { APIRoute } from 'typescript';
import { supabaseAdmin } from '@/lib/supabase';

export const POST: APIRoute = async (context) => {
  const { action, ...rest } = context.params;
  
  switch (action) {
    case 'signUp':
      const { data, error } = await supabaseAdmin.auth.signUp({
        email: rest.email,
        password: rest.password,
        options: {
          email: rest.email,
        },
      });
      return new Response(JSON.stringify({ data, error }), {
        headers: { 'Content-Type': 'application/json' },
      });
    
    case 'signIn':
      const { data, error: signInError } = await supabaseAdmin.auth.signInWithPassword({
        email: rest.email,
        password: rest.password,
      });
      return new Response(JSON.stringify({ data, error: signInError }), {
        headers: { 'Content-Type': 'application/json' },
      });
    
    case 'signOut':
      await supabaseAdmin.auth.signOut();
      return new Response(JSON.stringify({ success: true }), {
        headers: { 'Content-Type': 'application/json' },
      });
    
    default:
      return new Response(JSON.stringify({ error: 'Unknown action' }), {
        status: 400,
      });
  }
};
```

### 6. Row Level Security (RLS) Policies

The schema.sql includes RLS policies. To apply:

```powershell
# Using Supabase CLI
cd supabase
supabase db reset  # Applies schema.sql with all policies

# Or manually run against Supabase dashboard SQL editor
```

### 7. Storage Configuration for Admin

For admin dashboard image management:

1. Go to Supabase Dashboard → Storage
2. Create bucket: "admin-assets"
3. Set up CORS policy if needed for direct uploads

### 8. Edge Functions for Admin

Edge functions can be used for:
- Payment webhook handling
- Email notifications
- Data aggregation
- AI-assisted features

Create: `supabase/functions/payment-webhook.js`

```javascript
// Example: Razorpay webhook handler
export const handler = async (req) => {
  const { payload, signature } = req;
  
  // Verify webhook signature
  // Update subscription status in database
  // Send confirmation email
  
  return { status: 'success' };
};
```

### 9. Testing the Connection

```typescript
// Test supabase connection
const { data, error } = await supabase.from('organizations').select('*');
if (error) {
  console.error('Supabase connection error:', error);
} else {
  console.log('Connected to', data.length, 'organizations');
}
```

### 9. Security Checklist

- [ ] Service role key never exposed in frontend code
- [ ] Environment variables properly configured
- [ ] RLS policies tested and working
- [ ] Authentication flows verified
- [ ] CORS settings appropriate
- [ ] No secret keys in GitHub repository