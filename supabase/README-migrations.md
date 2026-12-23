# WebNexa Supabase Migrations

## Project Credentials
- **Project URL:** https://ebbxvguziftrpmreiqnu.supabase.co
- **Anon Key:** sb_publishable_Ugd8NDilsMBtAE_Qxu4ZQA_FjmpE-kJ
- **PostgreSQL URL:** postgresql://postgres:WebNexa@1328@db.ebbxvguziftrpmreiqnu.supabase.co:5432/postgres

## Apply Migrations

### Option 1: Using Supabase CLI (Recommended)

```powershell
# Install Supabase CLI if not already installed
npm install -g supabase

# Navigate to supabase directory
cd "D:\Project\ManagementApp\supabase"

# Login to Supabase (follow the prompts)
supabase login

# Link to your project
supabase link --project-ref ebbxvguziftrpmreiqnu

# Apply migrations
supabase db push
```

### Option 2: Using SQL Editor

1. Go to: https://supabase.com/dashboard
2. Login and navigate to your project: **ebbxvguziftrpmreiqnu**
3. Click **"SQL Editor"** on the left sidebar
4. Click **"New Query"**
5. Copy and paste the contents of `supabase/schema.sql`
6. Click **Run** (lightning bolt icon)

### Option 3: Using Migration File

```powershell
# Apply the initial migration
cd "D:\Project\ManagementApp\supabase"

supabase db reset  # This will apply all migrations and reset the database
```

## Verify Schema Was Applied

Run these SQL queries to verify:

```sql
-- Check tables exist
SELECT table_name FROM information_schema.tables 
WHERE table_schema = 'public' 
ORDER BY table_name;

-- Check organizations table has data
SELECT * FROM organizations LIMIT 5;

-- Check plans table has default plans
SELECT * FROM plans;

-- Check RLS is enabled
SELECT tablename, rowlevelsecurity FROM pg_tables 
WHERE schemaname = 'public';
```

## Test Connection from Flutter

Add this to your Flutter app to verify the connection:

```dart
import 'package:webnexa-mobile/core/supabase/supabase_config.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void testSupabaseConnection() async {
  // Initialize Supabase
  await initSupabase();
  
  // Get the client
  final supa = Supabase.instance.client;
  
  // Test connection - try to fetch organizations
  final response = await supa.from('organizations').select('count', head: true);
  print('Connection successful! Organizations count: ${response.count}');
  
  // Try fetching plans
  final plans = await supa.from('plans').select();
  print('Available plans: ${plans.length}');
}
```

## Supabase Dashboard Setup

1. **Authentication**: Go to Authentication → Settings → Enable "Anonymous Auth"
2. **Storage**: Go to Storage → Create bucket "business-images"
3. **Edge Functions**: Go to Functions → Deploy if needed (get-plans.js)
4. **Realtime**: Go to Realtime → Enable if needed for live updates

## PostgreSQL Connection Details

If you need to connect via a PostgreSQL client (DBeaver, Postbird, etc.):

```
Host: db.ebbxvguziftrpmreiqnu.supabase.co
Port: 5432
Database: postgres
User: postgres
Password: WebNexa
```

## Security Notes

⚠️ **Never commit the service_role key to client apps**
⚠️ **Keep the anon key safe** - it's safe for client-side use
✅ **Use environment variables** for production deployment
✅ **Row Level Security** is enabled on all tables via schema.sql

## Rollback

If you need to reset the database:

```powershell
cd "D:\Project\ManagementApp\supabase"
supabase db reset  # Destroys and recreates the database
```

Or run specific migrations manually from the migrations folder.