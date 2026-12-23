# Apply Schema via Supabase SQL Editor

## Quick Method (No Docker Required)

### Step 1: Open SQL Editor
1. Go to: https://supabase.com/dashboard
2. Login with your credentials
3. Navigate to your project: **ebbxvguziftrpmreiqnu**
4. Click **"SQL Editor"** in the left sidebar
5. Click **"New Query"**

### Step 2: Paste and Run Schema

Copy the entire contents of `supabase/schema.sql` and paste it into the SQL editor, then click **Run** (lightning bolt icon).

### Step 3: Verify Application

Run these verification queries:

```sql
-- Check tables
SELECT table_name FROM information_schema.tables 
WHERE table_schema = 'public' 
ORDER BY table_name;

-- Check organizations
SELECT * FROM organizations LIMIT 5;

-- Check default plans
SELECT * FROM plans;

-- Verify RLS is enabled
SELECT tablename, rowlevelsecurity FROM pg_tables 
WHERE schemaname = 'public';
```

### Step 4: Enable Anonymous Auth

1. In Supabase Dashboard, go to **Authentication → Settings**
2. Enable **"Anonymous Auth"** 
3. (Optional) Enable **"Email Auth"** for password login

### Step 5: Test Connection from Flutter

Add this Dart code to verify the connection works:

```dart
import 'package:webnexa-mobile/core/supabase/supabase_config.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void testConnection() async {
  await initSupabase();
  final supa = Supabase.instance.client;
  
  // Test organizations fetch
  final orgs = await supa.from('organizations').select('*');
  print('✅ Connected! Found ${orgs.length} organizations');
  
  // Fetch plans
  final plans = await supa.from('plans').select();
  print('✅ Found ${plans.length} subscription plans');
}
```

## Schema Summary

The following will be created in your Supabase project:

### Tables Created (14 total)
- `organizations` - Business records with multi-tenant isolation
- `users` - User accounts via Supabase Auth
- `organization_members` - User-org relationships
- `menu_categories` - Product categories
- `menu_items` - Individual menu items
- `website_settings` - Per-business configuration
- `business_images` - Uploaded images (logos, galleries)
- `business_hours` - Operating hours per day
- `reviews` - Customer reviews
- `subscriptions` - Subscription payment records
- `plans` - Subscription plans (4 default seeded)
- `orders` - Future: order management
- `order_items` - Future: order items

### Key Features
- ✅ UUID primary keys throughout
- ✅ Row Level Security (RLS) on all tables
- ✅ Organization isolation via `organization_id`
- ✅ 4 default subscription plans seeded
- ✅ Proper foreign key relationships
- ✅ Indexes for performance
- ✅ Triggers for `updated_at` timestamps

### Default Plans Seeded
| Plan | Price (monthly) | Features |
|------|-----------------|----------|
| Starter | $29 | Basic website, basic product management, limited customization |
| Growth | $79 | More customization, more products, analytics, additional features |
| Business | $159 | Advanced customization, multiple staff, advanced analytics, priority support |
| Enterprise | $499/year | Custom features, multiple branches, advanced integrations |

## After Schema Application

Once the schema is applied, you can:

1. **Test Flutter app**: `flutter run` - should connect to Supabase
2. **Login/test auth**: Anonymous sign-in will work
3. **Fetch data**: Organizations, menu items, settings will load
4. **Proceed to Phase 4 testing**: Flutter app integration

## Troubleshooting

**Error: "permission denied"**
- Ensure you're logged into Supabase dashboard
- Check that the project URL matches: `ebbxvguziftrpmreiqnu`

**Error: "syntax error"**
- Verify you pasted the entire `schema.sql` file contents
- Check that there are no missing commas or brackets

**Error: "already exists"**
- Tables may already exist from a previous attempt
- Run `supabase db reset` to start fresh, or use `DROP TABLE` statements

## Next Steps After Schema Application

Once schema is applied and Anonymous Auth is enabled:

1. Run `flutter pub get` in `webnexa-mobile`
2. Run `flutter run` to test the app
3. Test login flow (anonymous or email)
4. Fetch organizations from the dashboard
5. Proceed with business onboarding implementation

---