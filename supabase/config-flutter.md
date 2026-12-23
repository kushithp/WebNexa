# Flutter Mobile App - Supabase Configuration

## Setup Instructions

### 1. Create Supabase Project
1. Go to https://supabase.com/
2. Create a new project called "webnexa"
3. Note down these values:
   - Project URL
   - anon (public) key
   - service_role key (keep secret!)

### 2. Configure Flutter App

Create a file: `webnexa-mobile/lib/config.dart`

```dart
// Do NOT commit service_role keys to source control!
// Use environment variables for production

class SupabaseConfig {
  // Public - safe to commit
  static const String projectUrl = 'https://your-project-ref.supabase.co';
  
  // These should come from environment variables in production
  // For development, you can hardcode but never commit service_role!
  static String get anonKey => 'your-anon-key-here';
  
  // Never expose this in the mobile app!
  // static String serviceRoleKey = 'your-service-role-key'; // DANGEROUS
}
```

### 3. Initialize Supabase in main.dart

```dart
import 'package:supabase_flutter/supabase_flutter.dart';
import 'config.dart';

void main() {
  // Initialize Supabase with anon key only
  WidgetsFlutterBinding.ensureInitialized();
  
  runApp(Supabase(
    projectUrl: SupabaseConfig.projectUrl,
    anonKey: SupabaseConfig.anonKey,
    child: const WebNexaApp(),
  ));
}
```

### 4. Environment Variables (Recommended for Production)

Create a `.env` file (add to .gitignore):

```
SUPABASE_URL=https://your-project-ref.supabase.co
SUPABASE_ANON_KEY=your-anon-key-here
```

Then in your Flutter project:

```powershell
# Windows PowerShell
$env:SUPABASE_URL="https://your-project-ref.supabase.co"
$env:SUPABASE_ANON_KEY="your-anon-key-here"

# Run Flutter
flutter run
```

### 5. Supabase Services to Enable

In your Supabase dashboard, enable:
- ✅ Authentication
- ✅ Postgres SQL database
- ✅ Storage (for images)
- ✅ Realtime (for live updates - optional)
- ✅ Edge Functions (for backend logic)

### 6. Anonymous Authentication

For initial setup, allow anonymous sign-in:
1. Go to Supabase Dashboard → Authentication → Settings
2. Under "Anonymous Auth", toggle "Enable anonymous auth"
3. This allows users to sign in without email/password initially

### 7. Row Level Security (RLS)

The schema.sql file above includes RLS policies. To apply:

```powershell
# Using Supabase CLI
supabase db reset  # This applies the schema and RLS policies
```

Or manually run the schema.sql against your Supabase project's database.

### 8. Storage Bucket Configuration

For image uploads, create a storage bucket:

1. Go to Supabase Dashboard → Storage
2. Create bucket: "business-images"
3. Set public bucket: No (keep private, access via signed URLs)
4. Add CORS configuration if needed

### 9. Flutter Dependencies

Ensure these are in pubspec.yaml:

```yaml
dependencies:
  supabase_flutter: ^2.5.0
  # ... other deps
```

Run:
```powershell
cd webnexa-mobile
pnpm install  # or flutter pub get
```

### 10. Test Connection

```dart
// Test the connection
final supa = Supabase.instance;
print('Supabase URL: ${supa.client.auth.currentSession?.user.id}');
```

## Security Best Practices

⚠️ **NEVER** store `service_role_key` in the Flutter app
⚠️ **NEVER** expose Supabase URL/keys in client-side code publicly
✅ Use anonymous auth for initial development
✅ Implement proper auth (email/password) when ready
✅ Use Supabase Realtime only for genuine real-time needs
✅ Validate all inputs server-side via Edge Functions