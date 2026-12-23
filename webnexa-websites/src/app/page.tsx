import {
  HeroSection,
  AboutSection,
  ProductsSection,
  CategoryNav,
  ContactSection,
  Footer,
} from '@/components/restaurant';

interface RestaurantData {
  businessName: string;
  businessType: string;
  logoUrl: string;
  description: string;
  phone: string;
  address: string;
  websiteConfig: {
    primaryColor: string;
    secondaryColor: string;
    showReviews: boolean;
    showGallery: boolean;
  };
  categories: Category[];
  menuItems: MenuItem[];
  hours: BusinessHours[];
  reviews: Review[];
}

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

interface Review {
  customerName: string;
  rating: number;
  comment: string;
}

/* Sample data - in production, these come from Supabase */
const restaurantData: RestaurantData = {
  businessName: 'Mane Oota Restaurant',
  businessType: 'Restaurant',
  logoUrl: '/images/logo.png',
  description: 'Authentic South Indian cuisine with a modern twist',
  phone: '+91 98765 43210',
  address: '123 Food Street, Bangalore, Karnataka',
  websiteConfig: {
    primaryColor: '#101D36',
    secondaryColor: '#4263EB',
    showReviews: true,
    showGallery: true,
  },
  categories: [
    { id: '1', name: 'Breakfast', description: 'Morning favorites' },
    { id: '2', name: 'Main Course', description: 'Classic dishes' },
    { id: '3', name: 'Desserts', description: 'Sweet endings' },
  ],
  menuItems: [
    {
      id: '1',
      name: 'Neer Dosa',
      price: 60,
      description: 'Soft, crispy rice crepes',
      imageUrl: '/images/neer-dosa.jpg',
      isAvailable: true,
      isFeatured: true,
    },
    {
      id: '2',
      name: 'Idli Sambar',
      price: 50,
      description: 'Steamed rice cakes with lentil stew',
      imageUrl: '/images/idli-sambar.jpg',
      isAvailable: true,
      isFeatured: false,
    },
  ],
  hours: [
    { id: '1', dayOfWeek: 1, openingTime: '09:00', closingTime: '22:00', isClosed: false },
    { id: '2', dayOfWeek: 2, openingTime: '09:00', closingTime: '22:00', isClosed: false },
    { id: '3', dayOfWeek: 3, openingTime: '09:00', closingTime: '22:00', isClosed: false },
    { id: '4', dayOfWeek: 4, openingTime: '09:00', closingTime: '22:00', isClosed: false },
    { id: '5', dayOfWeek: 5, openingTime: '10:00', closingTime: '23:00', isClosed: false },
    { id: '6', dayOfWeek: 6, openingTime: '10:00', closingTime: '23:00', isClosed: true }, // Saturday closed
    { id: '7', dayOfWeek: 0, openingTime: '11:00', closingTime: '21:00', isClosed: false }, // Sunday
  ],
  reviews: [
    { customerName: 'Priya R.', rating: 5, comment: 'Best dosa in town!' },
    { customerName: 'Rahul K.', rating: 4, comment: 'Great service and food!' },
  ],
};

export default function HomePage() {
  return (
    <main className="min-h-screen">
      <HeroSection data={restaurantData} />
      <AboutSection data={restaurantData} />
      <ProductsSection data={restaurantData} />
      <CategoryNav data={restaurantData} />
      <ContactSection data={restaurantData} />
      <Footer />
    </main>
  );
}