interface AboutProps {
  data: {
    address: string;
    phone: string;
    description: string;
    websiteConfig: { primaryColor: string; secondaryColor: string };
  };
}

export function AboutSection({ data }: AboutProps) {
  return (
    <section className="py-24 md:py-32 bg-white">
      <div className="max-w-7xl mx-auto px-4">
        <div className="grid md:grid-cols-2 gap-12 items-center">
          <div>
            <h2 className="text-4xl font-bold text-primary mb-6">About Us</h2>
            <p className="text-lg text-gray-600 leading-relaxed">
              {data.description}
            </p>
            <div className="mt-8 pt-8 border-t border-gray-100">
              <h3 className="text-xl font-medium text-primary mb-3">Location</h3>
              <p className="text-gray-600">
                {data.address}
              </p>
              <p className="mt-2 text-gray-500">
                {data.phone}
              </p>
            </div>
          </div>

          <div className="relative">
            <div className="aspect-square rounded-xl overflow-hidden bg-gray-200">
              {/* Restaurant image placeholder */}
              <div className="h-full w-full bg-gradient-to-br from-primary/20 to-secondary/20 flex items-center justify-center">
                <svg className="w-32 h-32 text-primary" viewBox="0 0 24 24" fill="currentColor">
                  <path d="M12 2C6.48 2 2 6.48 2 12s4.48 10 10 10 10-4.48 10-10S17.52 2 12 2zm-2 14l-3.53 1.94 1.42 3.33-2.95.03-1.36-2.85L5.3 15.06l2.66-1.82 2.08 3.12L18.87 9.5l-3.47-2.05zM12 5.5l3.07 1.84-.98 2.38-2.06.57L12 9.65l-2.06-.57.98-2.38 3.07-1.84zm0 4.5c2.48 0 4.5 2.02 4.5 4.5s-2.02 4.5-4.5 4.5-4.5-2.02-4.5-4.5 2.02-4.5 4.5-4.5zm0 9.5c-1.38 0-2.5-1.12-2.5-2.5s1.12-2.5 2.5-2.5 2.5 1.12 2.5 2.5-1.12 2.5-2.5 2.5z" />
                </svg>
              </div>
            </div>
          </div>
        </div>
      </div>
    </section>
  );
}