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
  getBusinessHours,
  getApprovedReviews,
} from '@/supabase-client';

interface MenuItem {
  id: string;
  name: string;
  price: number;
  description: string;
  imageUrl: string | null;
  isAvailable: boolean;
  isFeatured: boolean;
}

interface Category {
  id: string;
  name: string;
  description: string;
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
  comment: string};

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

/*
  Dynamic page: /business/{slug}

  Example URLs:
  - /business/mane-oota
  - /business/pizza-place
  - /business/salons-4u

  The slug parameter is extracted from the URL and used to fetch
  the corresponding organization's data from Supabase.
*/

export async function(params: { slug: string }) {
  const { slug } = params;

  // Fetch organization by slug
  const org = await getOrganizationBySlug(slug);

  if (!org) {
    // Organization not found - show 404
    return {
      notFound: true,
    };
  }

  // Fetch related data
  const orgWithData = await getOrganizationWithData(slug);
  const menuItems = await getMenuItems(org.id);
  const settings = await getWebsiteSettings(org.id);
  const hours = await getBusinessHours(org.id);
  const reviews = await getApprovedReviews(org.id);

  // Extract categories from menu items
  const categories = [...new Set(
    menuItems.map((item: any): Category => ({
      id: item.id,
      name: item.category_id
        ? `Category ${item.category_id}`
        : item.name.split(' ')[0] || 'Featured',
      description: item.category?.description || '',
    }))
  )];

  // Build available menu items
  const availableMenuItems = menuItems
    .filter((item: any) => item.is_available)
    .map((item: any): MenuItem => ({
      id: item.id,
      name: item.name,
      price: item.price,
      description: item.description || '',
      imageUrl: item.image_url || null,
      isAvailable: item.is_available,
      isFeatured: item.is_featured,
    }));

  // Extract hours data
  const hoursData = hours?.map((hour: any) => ({
    id: hour.id,
    dayOfWeek: hour.day_of_week,
    openingTime: hour.opening_time,
    closingTime: hour.closing_time,
    isClosed: hour.is_closed,
  })) || [];

  // Format reviews
  const formattedReviews = reviews?.map((review: any) => ({
    customerName: review.customer_name,
    rating: review.rating,
    comment: review.comment,
  })) || [];

  return {
    props: {
      // Pass all data to the client component
      slug,
      organization: org,
      orgWithData,
      menuItems: availableMenuItems,
      categories,
      settings,
      hours: hoursData,
      reviews: formattedReviews,
    },
  };
}

export default function RestaurantPage({
  slug,
  organization,
  orgWithData,
  menuItems,
  categories,
  settings,
  hours,
  reviews,
}: {
  slug: string;
  organization: Organization;
  orgWithData: any;
  menuItems: MenuItem[];
  categories: Category[];
  settings: any;
  hours: BusinessHours[];
  reviews: Review[];
}) {
  // Extract website config
  const primaryColor = settings?.primary_color || '#101D36';
  const secondaryColor = settings?.secondary_color || '#4263EB';

  return (
    <main className="min-h-screen">
      <HeroSection data={{
        businessName: organization.business_name,
        description: organization.description,
        websiteConfig: {
          primaryColor,
          secondaryColor,
        },
        logoUrl: organization.logo_url,
      }} />
      <AboutSection data={{
        address: organization.address,
        phone: organization.phone,
        description: organization.description,
        websiteConfig: {
          primaryColor,
          secondaryColor,
        },
      }} />
      <ProductsSection data={{
        categories,
        menuItems,
      }} />
      <CategoryNav data={{
        categories,
      }} />
      <ContactSection data={{
        address: organization.address,
        phone: organization.phone,
        email: organization.email,
        websiteConfig: {
          primaryColor,
          secondaryColor,
        },
      }} />
      <Footer />
    </main>
  );
}