# WebNexa Supabase Backend

This directory contains the Supabase backend configuration and database migrations for the WebNexa SaaS platform.

## Project Setup

1. Create a Supabase project at https://supabase.com/
2. Run `supabase init` in this directory
3. Configure environment variables in each project

## Available Commands

```powershell
# Start local development
supabase start

# Stop local development
supabase stop

# Apply migrations
supabase db push

# Reset database (development only)
supabase db reset

# View logs
supabase logs
```

## Database Schema

The schema follows a multi-tenant architecture with strict Row Level Security (RLS).
All business data is isolated by `organization_id`.

## Core Tables

- `organizations` - Business/organization records
- `users` - User accounts (via Supabase Auth)
- `organization_members` - Many-to-many relationship between users and organizations
- `menu_categories` - Product categories for businesses
- `menu_items` - Individual products/menu items
- `website_settings` - Per-business website configuration
- `business_images` - Uploaded images (logos, galleries)
- `business_hours` - Operating hours per day
- `reviews` - Customer reviews
- `subscriptions` - Subscription payment records
- `plans` - Available subscription plans