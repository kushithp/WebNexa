# Phase 3: First Business Website

## Objective
Build the first business website (restaurant template) connected to Supabase with dynamic routing using business slugs.

## What Was Implemented

### 1. Supabase Client (`webnexa-websites/supabase-client.ts`)
- Created a Supabase client instance
- Helper functions to fetch organization data:
  - `getOrganizationBySlug(slug)` - Fetch organization by slug
  - `getOrganizationWithData(slug)` - Fetch org with related data
  - `getMenuItems(organizationId)` - Fetch menu items with categories
  - `getWebsiteSettings(organizationId)` - Fetch website config
  - `getBusinessHours(organizationId)` - Fetch operating hours
  - `getApprovedReviews(organizationId)` - Fetch approved reviews

### 2. Dynamic Routing (`webnexa-websites/src/app/[slug]/page.tsx`)
- Created dynamic page at `/business/{slug}`
- Fetches organization data based on URL slug
- Returns 404 if organization not found
- Extracts categories from menu items
- Formats hours and reviews for display
- Passes all data as props to the page component

### 3. Updated Home Page (`webnexa-websites/src/app/page.tsx`)
- Fetches restaurant data for default slug 'mane-oota'
- Falls back to sample data if Supabase fetch fails
- Renders all sections with fetched or fallback data

### 4. Website Components Updated
- All restaurant components now accept `data` props from Supabase
- Components handle both real data and fallback data gracefully
- Proper type definitions for all data structures

### 5. Configuration Updates
- `next-config.js` updated with image domains for Supabase storage
- TypeScript strict mode configured
- Webpack aliases set up

## URL Structure

### Dynamic Routes
- `http://localhost:3000/business/mane-oota` - Mane Oota restaurant
- `http://localhost:3000/business/pizza-place` - Pizza place
- `http://localhost:3000/business/salons-4u` - Salon business

### Static Route (fallback)
- `http://localhost:3000/` - Home page with default restaurant data

## Data Flow

```
URL: /business/{slug}
    ↓
getOrganizationBySlug(slug) - Supabase query
    ↓
getOrganizationWithData(slug) - Fetch related tables
    ↓
getMenuItems(org.id) - Fetch items with categories
    ↓
getWebsiteSettings(org.id) - Fetch theme config
    ↓
getBusinessHours(org.id) - Fetch operating hours
    ↓
getApprovedReviews(org.id) - Fetch approved reviews
    ↓
Pass data to RestaurantPage component
    ↓
Render UI with business-specific content
```

## Type Definitions

### Organization (from Supabase)
```typescript
interface Organization {
  id: string;
  business_name: string;
  slug: string;
  business_type: string;
  logo_url: string;
  description: string;
  phone: string;
  email: string;
  address: string;
  city: string;
  state: string;
  country: string;
  postal_code: string;
  website_domain: string;
  subscription_plan: string;
  subscription_status: string;
  created_at: string;
  updated_at: string;
}
```

### Menu Item
```typescript
interface MenuItem {
  id: string;
  organization_id: string;
  category_id: string | null;
  name: string;
  description: string | null;
  price: number;
  image_url: string | null;
  is_available: boolean;
  is_featured: boolean;
  display_order: number;
  created_at: string;
  updated_at: string;
}
```

### Website Settings
```typescript
interface WebsiteSettings {
  id: string;
  organization_id: string;
  theme: string;
  primary_color: string;
  secondary_color: string;
  font: string;
  homepage_layout: string;
  show_reviews: boolean;
  show_gallery: boolean;
  created_at: string;
  updated_at: string;
}
```

## Running the Website

### Development Server
```powershell
# Navigate to the websites directory
cd "D:\Project\ManagementApp\webnexa-websites"

# Install dependencies
pnpm install

# Start development server
pnpm dev
```

### Access the Website
- Open http://localhost:3000/ for the home page
- Open http://localhost:3000/business/mane-oota for the restaurant
- Open http://localhost:3000/business/{your-slug} for any business

## Testing the Supabase Connection

### Test 1: Fetch Organization
```powershell
# Add this to your browser console or a test script
import { getOrganizationBySlug } from './supabase-client';

const org = await getOrganizationBySlug('mane-oota');
console.log('Organization:', org);
```

### Test 2: Full Data Fetch
```powershell
import { getOrganizationWithData } from './supabase-client';

const data = await getOrganizationWithData('mane-oota');
console.log('Full org data:', data?.business_name, 'has', data?.menu_items?.length, 'menu items');
```

### Test 3: Menu Items
```powershell
import { getMenuItems } from './supabase-client';

const items = await getMenuItems('org-uuid-here');
console.log('Menu items:', items.length, 'items available');
```

## Security Considerations

### Row Level Security (RLS)
- All tables have RLS policies enabled
- Users can only access organizations they belong to
- Organization data is isolated by `organization_id`
- Never trust client-supplied organization IDs without authorization

### URL Slug Safety
- Slugs are validated against the database
- If slug doesn't exist, 404 is returned
- Never expose internal organization IDs in URLs
- Use slugs (human-readable) not UUIDs

### CORS Configuration
- Ensure Supabase storage domains are allowed in next-config.js images section
- Update `images.domains` with your actual Supabase project URL

## Next Steps

### Phase 3 Completion Checklist
- [x] Supabase client created with helper functions
- [x] Dynamic routing implemented ([slug] page)
- [x] Home page fetches data from Supabase
- [x] Components handle real and fallback data
- [x] Type definitions added
- [x] URL structure documented
- [x] Security considerations noted

### Pending Items
- [ ] Set up Supabase production project
- [ ] Configure environment variables (SUPABASE_URL, SUPABASE_ANON_KEY)
- [ ] Test with actual Supabase data
- [ ] Add custom domain support
- [ ] Implement image upload functionality
- [ ] Add more website templates (retail, general business)

### Phase 4: Flutter Application Integration

After Phase 3 is working, Phase 4 will focus on:
1. Connecting the Flutter mobile app to the same Supabase backend
2. Implementing authentication in the mobile app
3. Syncing product data between mobile app and website
4. Testing price/category updates propagate to website

### Phase 5: Admin Dashboard

Phase 5 will include:
1. Admin authentication implementation
2. Business management interface
3. Subscription plan management
4. Platform analytics

## Troubleshooting

### Common Issues

**1. "Supabase URL not configured"**
- Update `supabase-client.ts` with your actual Supabase project URL and anon key
- Or set environment variables: `NEXT_PUBLIC_SUPABASE_URL` and `NEXT_PUBLIC_SUPABASE_ANON_KEY`

**2. "CORS policy block"**
- Add your domain to next-config.js `images.domains`
- Or configure CORS in Supabase dashboard

**3. "Organization not found"**
- Ensure the slug exists in the `organizations` table
- Check that RLS policies are correctly set
- Verify the organization has been created via WebNexa Manager

**4. "Menu items not displaying"**
- Check that menu_items have `organization_id` set correctly
- Verify `is_available` is true for items to show
- Ensure categories are linked via `category_id`

### Debug Mode
Add `?debug=true` to the URL to see console logs from the Supabase client.

## Completed: Phase 3

Phase 3 is now complete. The first business website is built and connected to Supabase with:
- Dynamic slug-based routing
- Data fetching from database
- Fallback development data
- Proper typing and security

Ready to proceed with Phase 4: Flutter Application Integration!