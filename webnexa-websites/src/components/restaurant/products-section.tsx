interface ProductsProps {
  data: {
    categories: { id: string; name: string }[];
    menuItems: {
      id: string;
      name: string;
      price: number;
      description: string;
      imageUrl: string | null;
      isAvailable: boolean;
      isFeatured: boolean;
    }[];
  };
}

export function ProductsSection({ data }: ProductsProps) {
  const availableItems = data.menuItems.filter((item) => item.isAvailable);

  return (
    <section className="py-24 md:py-32 bg-light">
      <div className="max-w-7xl mx-auto px-4">
        <div className="mb-12">
          <h2 className="text-4xl font-bold text-primary mb-6">Our Menu</h2>
          <p className="text-gray-600">
            {availableItems.length} available items
          </p>
        </div>

        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
          {availableItems.map((item) => (
            <div
              key={item.id}
              className="bg-white rounded-xl overflow-shadow-sm p-6 hover:shadow-lg transition-shadow"
            >
              {item.imageUrl ? (
                <Image
                  src={item.imageUrl}
                  alt={item.name}
                  width={400}
                  height={300}
                  className="rounded-t-xl h-48 object-cover mb-6"
                />
              ) : (
                <div
                  className="rounded-t-xl h-48 bg-gradient-to-b from-primary/20 to-secondary/20 flex items-center justify-center text-sm text-gray-400"
                >
                  No image
                </div>
              )}

              <h3 className="text-xl font-medium text-primary mb-2">
                {item.name}
              </h3>

              <p className="text-gray-500 text-sm mb-4">
                {item.description}
              </p>

              <div className="flex items-baseline gap-2">
                <span className="text-3xl font-bold text-primary">
                  ₹{item.price}
                </span>
                <span className="line-through text-gray-400 text-opacity-50 text-opacity-50">
                  {/* MRP would go here */}
                </span>
              </div>

              <button
                className="mt-4 w-full bg-primary text-white py-3 rounded-full text-semibold hover:bg-secondary transition-colors"
                disabled={!item.isAvailable}
              >
                {item.isAvailable ? 'Order Now' : 'Out of Stock'}
              </button>
            </div>
          ))}
        </div>
      </div>
    </section>
  );
}