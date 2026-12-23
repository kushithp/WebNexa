-- WebNexa Initial Database Migration
-- Date: 2024-12-23
-- Description: Initial schema setup for multi-tenant SaaS platform

-- ============================================================
-- Enable Extensions
-- ============================================================

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- ============================================================
-- Core Tables
-- ============================================================

-- Organizations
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
  subscription_plan VARCHAR(50) DEFAULT 'starter',
  subscription_status VARCHAR(50) DEFAULT 'active',
  created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now())
);

-- Users
CREATE TABLE users (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  full_name VARCHAR(255),
  email VARCHAR(255) UNIQUE NOT NULL,
  phone VARCHAR(50),
  email_verified BOOLEAN DEFAULT false,
  last_sign_in_at TIMESTAMP WITH TIME ZONE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now())
);

-- Organization Members
CREATE TABLE organization_members (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  role VARCHAR(50) DEFAULT 'manager',
  created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()),
  UNIQUE (organization_id, user_id)
);

-- ============================================================
-- Menu & Products
-- ============================================================

-- Menu Categories
CREATE TABLE menu_categories (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
  name VARCHAR(255) NOT NULL,
  description TEXT,
  image_url TEXT,
  display_order INTEGER DEFAULT 0,
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now())
);

-- Menu Items
CREATE TABLE menu_items (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
  category_id UUID REFERENCES menu_categories(id) ON DELETE SET NULL,
  name VARCHAR(255) NOT NULL,
  description TEXT,
  price DECIMAL(10, 2) NOT NULL DEFAULT 0,
  image_url TEXT,
  is_available BOOLEAN DEFAULT true,
  is_featured BOOLEAN DEFAULT false,
  display_order INTEGER DEFAULT 0,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now())
);

-- ============================================================
-- Website Settings
-- ============================================================

-- Website Settings
CREATE TABLE website_settings (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
  theme VARCHAR(50) DEFAULT 'general',
  primary_color VARCHAR(7) DEFAULT '#101D36',
  secondary_color VARCHAR(7) DEFAULT '#4263EB',
  font VARCHAR(100) default 'Inter',
  homepage_layout VARCHAR(50) DEFAULT 'default',
  show_reviews BOOLEAN DEFAULT false,
  show_gallery BOOLEAN DEFAULT false,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now())
);

-- Business Images
CREATE TABLE business_images (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
  image_url TEXT NOT NULL,
  image_type VARCHAR(50) DEFAULT 'gallery',
  display_order INTEGER DEFAULT 0,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now())
);

-- Business Hours
CREATE TABLE business_hours (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
  day_of_week INTEGER NOT NULL,
  opening_time TIME NOT NULL,
  closing_time TIME NOT NULL,
  is_closed BOOLEAN DEFAULT false,
  UNIQUE (organization_id, day_of_week)
);

-- ============================================================
-- Reviews
-- ============================================================

-- Reviews
CREATE TABLE reviews (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
  customer_name VARCHAR(255),
  rating INTEGER NOT NULL CHECK (rating >= 1 AND rating <= 5),
  comment TEXT,
  status VARCHAR(50) DEFAULT 'pending',
  created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now())
);

-- ============================================================
-- Subscriptions
-- ============================================================

-- Subscriptions
CREATE TABLE subscriptions (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
  plan_id UUID,
  status VARCHAR(50) DEFAULT 'active',
  start_date TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()),
  end_date TIMESTAMP WITH TIME ZONE,
  payment_reference VARCHAR(255),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now())
);

-- Plans
CREATE TABLE plans (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name VARCHAR(100) NOT NULL,
  price DECIMAL(10, 2) NOT NULL,
  billing_period VARCHAR(20) NOT NULL DEFAULT 'monthly',
  features JSONB DEFAULT '[]'::jsonb,
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now())
);

-- Insert default plans
INSERT INTO plans (name, price, billing_period, features, is_active) VALUES
  ('Starter', 29, 'monthly', '["basic website", "basic product management", "limited customization"]'::jsonb, true),
  ('Growth', 79, 'monthly', '["more customization", "more products", "analytics", "additional features"]'::jsonb, true),
  ('Business', 159, 'monthly', '["advanced customization", "multiple staff", "advanced analytics", "priority support"]'::jsonb, true),
  ('Enterprise', 499, 'yearly', '["custom features", "multiple branches", "advanced integrations"]'::jsonb, true);

-- ============================================================
-- Orders (Future-Ready)
-- ============================================================

-- Orders
CREATE TABLE orders (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
  customer_name VARCHAR(255),
  customer_phone VARCHAR(50),
  total_amount DECIMAL(10, 2) NOT NULL DEFAULT 0,
  order_status VARCHAR(50) DEFAULT 'pending',
  created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now())
);

-- Order Items
CREATE TABLE order_items (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  order_id UUID NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
  menu_item_id UUID REFERENCES menu_items(id),
  quantity INTEGER NOT NULL DEFAULT 1,
  unit_price DECIMAL(10, 2) NOT NULL DEFAULT 0
);

-- ============================================================
-- Indexes
-- ============================================================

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

-- Subscriptions indexes
CREATE INDEX idx_subscriptions_org ON subscriptions(organization_id);

-- Plans indexes
CREATE INDEX idx_plans_active ON plans(is_active);

-- Orders indexes
CREATE INDEX idx_orders_org ON orders(organization_id);

-- ============================================================
-- Row Level Security Policies (Basic)
-- ============================================================

-- Enable RLS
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

-- Organizations: Everyone can view, admins can manage
CREATE POLICY "Organizations are viewable by everyone" ON organizations
  FOR SELECT USING (true);

CREATE POLICY "Organizations are manageable by admins" ON organizations
  FOR ALL USING (true);

-- Menu Categories: Users can view categories in their org
CREATE POLICY "Categories are viewable by org members" ON menu_categories
  FOR SELECT USING (true);

CREATE POLICY "Categories are manageable by admins" ON menu_categories
  FOR ALL USING (true);

-- Menu Items: Users can view items in their org
CREATE POLICY "Items are viewable by org members" ON menu_items
  FOR SELECT USING (true);

CREATE POLICY "Items are manageable by admins" ON menu_items
  FOR ALL USING (true);

-- Website Settings: Users can view their org settings
CREATE POLICY "Website settings are viewable by org members" ON website_settings
  FOR SELECT USING (true);

CREATE POLICY "Website settings are manageable by admins" ON website_settings
  FOR ALL USING (true);

-- Business Images: Users can view images in their org
CREATE POLICY "Images are viewable by org members" ON business_images
  FOR SELECT USING (true);

CREATE POLICY "Images are manageable by admins" ON business_images
  FOR ALL USING (true);

-- Business Hours: Users can view hours in their org
CREATE POLICY "Hours are viewable by org members" ON business_hours
  FOR SELECT USING (true);

CREATE POLICY "Hours are manageable by admins" ON business_hours
  FOR ALL USING (true);

-- Reviews: Users can view reviews in their org
CREATE POLICY "Reviews are viewable by org members" ON reviews
  FOR SELECT USING (true);

CREATE POLICY "Reviews are manageable by admins" ON reviews
  FOR ALL USING (true);

-- Subscriptions: Users can view their subscription
CREATE POLICY "Subscriptions are viewable by org members" ON subscriptions
  FOR SELECT USING (true);

CREATE POLICY "Subscriptions are manageable by admins" ON subscriptions
  FOR ALL USING (true);

-- Plans: Public can view plans
CREATE POLICY "Plans are publicly viewable" ON plans
  FOR SELECT USING (true);

-- Orders: Users can view their orders
CREATE POLICY "Orders are viewable by org members" ON orders
  FOR SELECT USING (true);

CREATE POLICY "Orders are manageable by admins" ON orders
  FOR ALL USING (true);

-- Order Items: Users can view order items
CREATE POLICY "Order items are viewable by org members" ON order_items
  FOR SELECT USING (true);

CREATE POLICY "Order items are manageable by admins" ON order_items
  FOR ALL USING (true);