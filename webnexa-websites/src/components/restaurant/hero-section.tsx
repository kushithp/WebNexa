import Image from 'next/image';

interface HeroProps {
  data: {
    businessName: string;
    description: string;
    websiteConfig: { primaryColor: string; secondaryColor: string };
    logoUrl: string;
  };
}

export function HeroSection({ data }: HeroProps) {
  return (
    <section className="bg-gradient-to-b from-primary to-secondary text-white py-24 md:py-32 relative overflow-hidden">
      <div className="relative max-w-7xl mx-auto px-4">
        <div className="absolute inset-0">
          <div className="absolute top-0 left-0 w-full h-96 -z-10 opacity-10 blur-2xl bg-primary/30"></div>
        </div>

        <div className="relative z-10 text-center">
          <Image
            src={data.logoUrl}
            alt={data.businessName}
            width={120}
            height={40}
            className="mx-auto mb-8"
            priority
          />

          <h1 className="text-5xl md:text-7xl font-bold tracking-tight mb-6">
            {data.businessName}
          </h1>

          <p className="text-lg md:text-xl max-w-2xl mx-auto mb-10">
            {data.description}
          </p>

          <div className="flex flex-col sm:flex-row gap-4 justify-center">
            <a href="#menu" className="bg-secondary text-white px-8 py-4 rounded-full text-semibold hover:bg-primary transition-colors">
              View Menu
            </a>
            <a href="#about" className="border-2 border-white text-white px-8 py-4 rounded-full hover:bg-primary transition-colors">
              Learn More
            </a>
          </div>
        </div>
      </div>

      {/* Decorative shapes */}
      <div className="absolute -bottom-4 -left-4 w-64 h-64 bg-primary/5 rounded-full blur-lg opacity-70"></div>
      <div className="absolute -top-4 -right-4 w-32 h-32 bg-secondary/5 rounded-full blur-lg opacity-70"></div>
    </section>
  );
}