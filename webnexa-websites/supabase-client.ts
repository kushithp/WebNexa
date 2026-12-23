import { createClient, SupabaseClient } from '@supabase/supabase-js';

// Configuration - these should come from environment variables
// In production, use: process.env.NEXT_PUBLIC_SUPABASE_URL and .ANON_KEY

// For development, we'll use placeholder values
// TODO: Replace with your actual Supabase project URL and anon key

const supabaseUrl = 'https://your-project-ref.supabase.co';
const supabaseAnonKey = 'your-anon-key-here';

export const supabase: SupabaseClient = createClient(supabaseUrl, supabaseAnonKey);

// Helper functions for WebNexa website

// Get organization by slug
export async function getOrganizationBySlug(slug: string) {
  const { data, error } = await supabase
    .from('organizations')
    .select('*')
    .eq('slug', slug)
    .single();

  if (error) {
    console.error('Error fetching organization:', error);
    return null;
  }

  return data;
}

// Get organization with related data
export async function getOrganizationWithData(slug: string) {
  const { data, error } = await supabase
    .from('organizations')
    .select(`
      *,
      website_settings,
      business_images,
      business_hours,
      menu_categories (
        *,
        menu_items (*)
      ),
      reviews (*)
    `)
    .eq('slug', slug)
    .single();

  if (error) {
    console.error('Error fetching organization with data:', error);
    return null;
  }

  return data;
}

// Get menu items for an organization
export async function getMenuItems(organizationId: string, onlyAvailable: boolean = true) {
  let query = supabase
    .from('menu_items')
    .select(`
      *,
      menu_categories (*)
    `)
    .eq('organization_id', organizationId);

  if (onlyAvailable) {
    query = query.eq('is_available', true);
  }

  const { data, error } = await query;

  if (error) {
    console.error('Error fetching menu items:', error);
    return [];
  }

  return data;
}

// Get website settings
export async function getWebsiteSettings(organizationId: string) {
  const { data, error } = await supabase
    .from('website_settings')
    .select('*')
    .eq('organization_id', organizationId)
    .single();

  if (error) {
    console.error('Error fetching website settings:', error);
    return null;
  }

  return data;
}

// Get business hours
export async function getBusinessHours(organizationId: string) {
  const { data, error } = await supabase
    .from('business_hours')
    .select('*')
    .eq('organization_id', organizationId);

  if (error) {
    console.error('Error fetching business hours:', error);
    return [];
  }

  return data;
}

// Get business images
export async function getBusinessImages(organizationId: string, imageType: string = 'gallery') {
  const { data, error } = await supabase
    .from('business_images')
    .select('*')
    .eq('organization_id', organizationId)
    .eq('image_type', imageType);

  if (error) {
    console.error('Error fetching business images:', error);
    return [];
  }

  return data;
}

// Get approved reviews
export async function getApprovedReviews(organizationId: string) {
  const { data, error } = await supabase
    .from('reviews')
    .select('*')
    .eq('organization_id', organizationId)
    .eq('status', 'approved');

  if (error) {
    console.error('Error fetching reviews:', error);
    return [];
  }

  return data;
}