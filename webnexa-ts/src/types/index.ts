export type Organization = {
  id: string;
  business_name: string;
  slug: string;
  business_type: string;
  logo_url: string | null;
  description: string;
  phone: string;
  email: string;
  address: string;
  city: string;
  state: string;
  country: string;
  postal_code: string;
  website_domain: string | null;
  subscription_plan: string;
  subscription_status: 'active' | 'inactive' | 'suspended';
  created_at: string;
  updated_at: string;
};

export type User = {
  id: string;
  full_name: string | null;
  email: string;
  phone: string | null;
  created_at: string;
};

export type OrganizationMember = {
  id: string;
  organization_id: string;
  user_id: string;
  role: 'owner' | 'admin' | 'manager';
  created_at: string;
};

export type MenuCategory = {
  id: string;
  organization_id: string;
  name: string;
  description: string | null;
  image_url: string | null;
  display_order: number;
  is_active: boolean;
  created_at: string;
  updated_at: string;
};

export type MenuItem = {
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
};

export type WebsiteSettings = {
  id: string;
  organization_id: string;
  theme: 'restaurant' | 'retail' | 'general' | 'minimal';
  primary_color: string;
  secondary_color: string;
  font: string;
  homepage_layout: string;
  show_reviews: boolean;
  show_gallery: boolean;
  created_at: string;
  updated_at: string;
};

export type BusinessImage = {
  id: string;
  organization_id: string;
  image_url: string;
  image_type: 'gallery' | 'logo' | 'category' | 'menu';
  display_order: number;
  created_at: string;
};

export type BusinessHours = {
  id: string;
  organization_id: string;
  day_of_week: number;
  opening_time: string;
  closing_time: string;
  is_closed: boolean;
};

export type Review = {
  id: string;
  organization_id: string;
  customer_name: string;
  rating: number;
  comment: string;
  status: 'pending' | 'approved' | 'rejected';
  created_at: string;
};

export type Subscription = {
  id: string;
  organization_id: string;
  plan_id: string;
  status: 'active' | 'cancelled' | 'expired';
  start_date: string;
  end_date: string;
  payment_reference: string | null;
};

export type Plan = {
  id: string;
  name: string;
  price: number;
  billing_period: 'monthly' | 'yearly';
  features: string[];
  is_active: boolean;
};

export type Order = {
  id: string;
  organization_id: string;
  customer_name: string;
  customer_phone: string;
  total_amount: number;
  order_status: 'pending' | 'confirmed' | 'preparing' | 'delivered' | 'cancelled';
  created_at: string;
};

export type OrderItem = {
  id: string;
  order_id: string;
  menu_item_id: string;
  quantity: number;
  unit_price: number;
};