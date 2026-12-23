import {
  HeroSection,
  AboutSection,
  ProductsSection,
  CategoryNav,
  ContactSection,
  Footer,
} from '@/components/restaurant';

import {
  getOrganizationBySlug,
  getOrganizationWithData,
  getMenuItems,
  getWebsiteSettings,
} from '@/supabase-client';

// Types for the data we fetch
interface Category {
  id: string;
  name: string;
  description: string;
}

interface MenuItem {
  id: string;
  name: string;
  price: number;
  description: string;
  imageUrl: string | null;
  isAvailable: boolean;
  isFeatured: boolean;
}

interface BusinessHours {
  id: string;
  dayOfWeek: number;
  openingTime: string;
  closingTime: string;
  isClosed: boolean;
}

interface Review {
  customerName: string;
  rating: number;
  comment: string;
}

/*
  In a real application, the slug would come from the URL parameter.
  For now, we'll fetch data for the default organization or use fallback data.

  URL pattern: /business/{slug}
  Example: /business/mane-oota or /business/pizza-place
*/
async function fetchRestaurantData(slug: string = 'mane-oota') {
  // Try to fetch from Supabase
  const org = await getOrganizationBySlug(slug);

  if (org) {
    // Fetch related data
    const orgWithData = await getOrganizationWithData(slug);
    const menuItems = await getMenuItems(org.id);
    const settings = await getWebsiteSettings(org.id);
    const hours = await getBusinessHours(org.id);
    const reviews = await getApprovedReviews(org.id);

    return {
      org,
      orgWithData,
      menuItems,
      settings,
      hours,
      reviews,
    };
  }

  // Fallback: return sample data for development
  return {
    org: {
      id: 'dev-org-1',
      business_name: 'Sample Restaurant',
      slug: 'sample-restaurant',
      business_type: 'Restaurant',
      logo_url: '/images/logo.png',
      description: 'A sample restaurant for development',
      phone: '+91 98765 43210',
      email: 'info@samplerestaurant.com',
      address: 'Sample Address, City',
      city: 'Sample City',
      state: 'State',
      country: 'Country',
      postal_code: '12345',
      website_domain: 'samplerestaurant.webnexa.com',
      subscription_plan: 'growth',
      subscription_status: 'active',
      created_at: new Date().toISOString(),
      updated_at: new Date().toISOString(),
    } as any,
    orgWithData: null,
    menuItems: [],
    settings: null,
    hours: [],
    reviews: [],
  };
}

export default async function HomePage() {
  // Fetch data for the default slug (or try to get from URL)
  // In production, you'd use: const slug = await param('slug') from the URL
  const slug = 'mane-oota'; // Default for development

  const data = await fetchRestaurantData(slug);

  const {
    org,
    orgWithData,
    menuItems,
    settings,
    hours,
    reviews,
  } = data;

  // Extract categories from menu items
  const categories = [...new Set(menuItems.map(item => ({
    id: item.id,
    name: item.name.split(' ')[0], // Simple category extraction
    description: '',
  })))];

  // Build available menu items
  const availableMenuItems = menuItems
    .filter((item: any) => item.is_available)
    .map((item: any) => ({
      id: item.id,
      name: item.name,
      price: item.price,
      description: item.description || '',
      imageUrl: item.image_url || null,
      isAvailable: item.is_available,
      isFeatured: item.is_featured,
    }));

  // Extract hours data
  const hoursData = hours.map((hour: any) => ({
    id: hour.id,
    dayOfWeek: hour.day_of_week,
    openingTime: hour.opening_time,
    closingTime: hour.closing_time,
    isClosed: hour.is_closed,
  }));

  // Format reviews
  const formattedReviews = reviews.map((review: any) => ({
    customerName: review.customer_name,
    rating: review.rating,
    comment: review.comment,
  }));

  return (
    <main className="min-h-screen">
      <HeroSection data={{
        businessName: org?.business_name || 'Restaurant',
        description: org?.description || 'Authentic cuisine with a modern twist',
        websiteConfig: {
          primaryColor: settings?.primary_color || '#101D36',
          secondaryColor: settings?.secondary_color || '#4263EB',
        },
        logoUrl: org?.logo_url || '/images/logo.png',
      }} />
      <AboutSection data={{
        address: org?.address || '123 Food Street',
        phone: org?.phone || '+91 98765 43210',
        description: org?.description || 'Serving authentic dishes since 2024',
        websiteConfig: {
          primaryColor: settings?.primary_color || '#101D36',
          secondaryColor: settings?.secondary_color || '#4263EB',
        },
      }} />
      <ProductsSection data={{
        categories: categories.slice(0, 6), // Show first 6 categories
        menuItems: availableMenuItems,
      }} />
      <CategoryNav data={{
        categories: categories.slice(0, 4), // Show first 4 categories
      }} />
      <ContactSection data={{
        address: org?.address || '123 Food Street, Sample City',
        phone: org?.phone || '+91 98765 43210',
        email: org?.email || 'info@samplerestaurant.com',
        websiteConfig: {
          primaryColor: settings?.primary_color || '#101D36',
          secondaryColor: settings?.secondary_color || '#4263EB',
        },
      }} />
      <Footer />
    </main>
  );
}