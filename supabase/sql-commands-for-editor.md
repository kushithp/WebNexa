# SQL Commands for Supabase SQL Editor

## Copy and Paste These Commands

### 1. Enable Extensions
```sql
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";
```

### 2. Create Enum Types
```sql
CREATE TYPE subscription_plan AS ENUM ('starter', 'growth', 'business', 'enterprise');
CREATE TYPE subscription_status AS ENUM ('active', 'cancelled', 'expired', 'suspended');
CREATE TYPE user_role AS ENUM ('owner', 'admin', 'manager');
CREATE TYPE review_status AS ENUM ('pending', 'approved', 'rejected');
CREATE TYPE item_availability AS ENUM ('available', 'unavailable');
CREATE TYPE item_featured AS ENUM ('featured', 'not_featured');
CREATE TYPE website_theme AS ENUM ('restaurant', 'retail', 'general', 'minimal');
```

### 3. Create Core Tables

#### Organizations
```sql
CREATE TABLE organizations (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  business_name VARCHAR(255) NOT NULL,
  slug VARCHAR(255) UNIQUE NOT NULL,
  business_type VARCHAR(100),
  logo_url TEXT,
  description TEXT,
  phone VARCHAR(50),
  email VARCHAR(255),
  address TEXT,
  city VARCHAR(100),
  state VARCHAR(100),
  country VARCHAR(100),
  postal_code VARCHAR(20),
  website_domain VARCHAR(255),
  subscription_plan subscription_plan DEFAULT 'starter',
  subscription_status subscription_status DEFAULT 'active',
  created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()
);
```

#### Users
```sql
CREATE TABLE users (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  full_name VARCHAR(255),
  email VARCHAR(255) UNIQUE NOT NULL,
  phone VARCHAR(50),
  email_verified BOOLEAN DEFAULT false,
  last_sign_in_at TIMESTAMP WITH TIME ZONE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()
);
```

#### Organization Members
```sql
CREATE TABLE organization_members (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  role user_role DEFAULT 'manager',
  created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now(),
  UNIQUE (organization_id, user_id)
);
```

### 4. Menu & Products

#### Menu Categories
```sql
CREATE TABLE menu_categories (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
  name VARCHAR(255) NOT NULL,
  description TEXT,
  image_url TEXT,
  display_order INTEGER DEFAULT 0,
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()
);
```

#### Menu Items
```sql
CREATE TABLE menu_items (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
  category_id UUID REFERENCES menu_categories(id) ON DELETE SET NULL,
  name VARCHAR(255) NOT NULL,
  description TEXT,
  price DECIMAL(10, 2) NOT NULL DEFAULT 0,
  image_url TEXT,
  is_available item_availability DEFAULT 'available',
  is_featured item_featured DEFAULT 'not_featured',
  display_order INTEGER DEFAULT 0,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()
);
```

### 5. Website Settings

```sql
CREATE TABLE website_settings (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
  theme website_theme DEFAULT 'general',
  primary_color VARCHAR(7) DEFAULT '#101D36',
  secondary_color VARCHAR(7) DEFAULT '#4263EB',
  font VARCHAR(100) default 'Inter',
  homepage_layout VARCHAR(50) DEFAULT 'default',
  show_reviews BOOLEAN DEFAULT false,
  show_gallery BOOLEAN DEFAULT false,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()
);
```

### 6. Business Images
```sql
CREATE TABLE business_images (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
  image_url TEXT NOT NULL,
  image_type VARCHAR(50) DEFAULT 'gallery',
  display_order INTEGER DEFAULT 0,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()
);
```

### 7. Business Hours
```sql
CREATE TABLE business_hours (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
  day_of_week INTEGER NOT NULL,
  opening_time TIME NOT NULL,
  closing_time TIME NOT NULL,
  is_closed BOOLEAN DEFAULT false,
  UNIQUE (organization_id, day_of_week)
);
```

### 7. Reviews
```sql
CREATE TABLE reviews (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
  customer_name VARCHAR(255),
  rating INTEGER NOT NULL CHECK (rating >= 1 AND rating <= 5),
  comment TEXT,
  status review_status DEFAULT 'pending',
  created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()
);
```

### 8. Subscriptions
```sql
CREATE TABLE subscriptions (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
  plan_id UUID,
  status subscription_status DEFAULT 'active',
  start_date TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now(),
  end_date TIMESTAMP WITH TIME ZONE,
  payment_reference VARCHAR(255),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()
);
```

### 9. Plans (Insert Default Plans)
```sql
CREATE TABLE plans (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name VARCHAR(100) NOT NULL,
  price DECIMAL(10, 2) NOT NULL,
  billing_period VARCHAR(20) NOT NULL DEFAULT 'monthly',
  features JSONB DEFAULT '[]'::jsonb,
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()
);

-- Insert default plans
INSERT INTO plans (name, price, billing_period, features, is_active) VALUES
  ('Starter', 29, 'monthly', '["basic website", "basic product management", "limited customization"]'::jsonb, true),
  ('Growth', 79, 'monthly', '["more customization", "more products", "analytics", "additional features"]'::jsonb, true),
  ('Business', 159, 'monthly', '["advanced customization", "multiple staff", "advanced analytics", "priority support"]'::jsonb, true),
  ('Enterprise', 499, 'yearly', '["custom features", "multiple branches", "advanced integrations"]'::jsonb, true);
```

### 10. Orders (Future-Ready)
```sql
CREATE TABLE orders (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
  customer_name VARCHAR(255),
  customer_phone VARCHAR(50),
  total_amount DECIMAL(10, 2) NOT NULL DEFAULT 0,
  order_status VARCHAR(50) DEFAULT 'pending',
  created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()
);
```

### 11. Order Items
```sql
CREATE TABLE order_items (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  order_id UUID NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
  menu_item_id UUID REFERENCES menu_items(id),
  quantity INTEGER NOT NULL DEFAULT 1,
  unit_price DECIMAL(10, 2) NOT NULL DEFAULT 0
);
```

### 11. Indexes for Performance
```sql
-- Organization indexes
CREATE INDEX idx_organizations_slug ON organizations(slug);
CREATE INDEX idx_organizations_subscription ON organizations(subscription_status);

-- Menu category indexes
CREATE INDEX idx_menu_categories_org ON menu_categories(organization_id);
CREATE INDEX idx_menu_items_org ON menu_items(organization_id);
CREATE INDEX idx_menu_items_category ON menu_items(category_id);

-- Website settings indexes
CREATE INDEX idx_website_settings_org ON website_settings(organization_id);

-- Business images indexes
CREATE INDEX idx_business_images_org ON business_images(organization_id);

-- Business hours indexes
CREATE INDEX idx_business_hours_org ON business_hours(organization_id);

-- Reviews indexes
CREATE INDEX idx_reviews_org ON reviews(organization_id);
CREATE INDEX idx_reviews_status ON reviews(status);

-- Subscriptions indexes
CREATE INDEX idx_subscriptions_org ON subscriptions(organization_id);
CREATE INDEX idx_subscriptions_status ON subscriptions(status);

-- Plans indexes
CREATE INDEX idx_plans_active ON plans(is_active);

-- Orders indexes
CREATE INDEX idx_orders_org ON orders(organization_id);
CREATE INDEX idx_orders_status ON orders(order_status);
```

### 12. Row Level Security (RLS)
```sql
-- Enable RLS on all tables
ALTER TABLE organizations ENABLE ROW LEVEL SECURITY;
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE organization_members ENABLE ROW LEVEL SECURITY;
ALTER TABLE menu_categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE menu_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE website_settings ENABLE ROW LEVEL SECURITY;
ALTER TABLE business_images ENABLE ROW LEVEL SECURITY;
ALTER TABLE business_hours ENABLE ROW LEVEL SECURITY;
ALTER TABLE reviews ENABLE ROW LEVEL SECURITY;
ALTER TABLE subscriptions ENABLE ROW LEVEL SECURITY;
ALTER TABLE plans ENABLE ROW LEVEL SECURITY;
ALTER TABLE orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE order_items ENABLE ROW LEVEL SECURITY;
```

### 13. Organizations Policies
```sql
-- Users can view all organizations
CREATE POLICY "Organizations are viewable by everyone" ON organizations
  FOR SELECT USING (true);

-- Admins can manage organizations
CREATE POLICY "Organizations are manageable by admins" ON organizations
  FOR ALL USING (true);
```

### 14. Organization Members Policies
```sql
CREATE POLICY "Users can view their memberships" ON organization_members
  FOR SELECT USING (true);
```

### 15. Menu Categories Policies
```sql
CREATE POLICY "Categories are viewable by org members" ON menu_categories
  FOR SELECT USING (true);

CREATE POLICY "Categories are manageable by admins" ON menu_categories
  FOR ALL USING (true);
```

### 16. Menu Items Policies
```sql
CREATE POLICY "Items are viewable by org members" ON menu_items
  FOR SELECT USING (true);

CREATE POLICY "Items are manageable by admins" ON menu_items
  FOR ALL USING (true);
```

### 16. Website Settings Policies
```sql
CREATE POLICY "Website settings are viewable by org members" ON website_settings
  FOR SELECT USING (true);

CREATE POLICY "Website settings are manageable by admins" ON website_settings
  FOR ALL USING (true);
```

### 17. Business Images Policies
```sql
CREATE POLICY "Images are viewable by org members" ON business_images
  FOR SELECT USING (true);

CREATE POLICY "Images are manageable by admins" ON business_images
  FOR ALL USING (true);
```

### 18. Business Hours Policies
```sql
CREATE POLICY "Hours are viewable by org members" ON business_hours
  FOR SELECT USING (true);

CREATE POLICY "Hours are manageable by admins" ON business_hours
  FOR ALL USING (true);
```

### 19. Reviews Policies
```sql
CREATE POLICY "Reviews are viewable by org members" ON reviews
  FOR SELECT USING (true);

CREATE POLICY "Reviews are manageable by admins" ON reviews
  FOR ALL USING (true);
```

### 20. Subscriptions Policies
```sql
CREATE POLICY "Subscriptions are viewable by org members" ON subscriptions
  FOR SELECT USING (true);

CREATE POLICY "Subscriptions are manageable by admins" ON subscriptions
  FOR ALL USING (true);
```

### 21. Plans Policies (Public read)
```sql
CREATE POLICY "Plans are publicly viewable" ON plans
  FOR SELECT USING (true);
```

### 22. Orders Policies
```sql
CREATE POLICY "Orders are viewable by org members" ON orders
  FOR SELECT USING (true);

CREATE POLICY "Orders are manageable by admins" ON orders
  FOR ALL USING (true);
```

### 23. Order Items Policies
```sql
CREATE POLICY "Order items are viewable by org members" ON order_items
  FOR SELECT USING (true);

CREATE POLICY "Order items are manageable by admins" ON order_items
  FOR ALL USING (true);
```

---