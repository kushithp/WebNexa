interface CategoryNavProps {
  data: {
    categories: { id: string; name: string }[];
  };
}

export function CategoryNav({ data }: CategoryNavProps) {
  return (
    <section className="py-12 bg-white border-y border-gray-100">
      <div className="max-w-7xl mx-auto px-4">
        <div className="flex flex-wrap justify-center gap-4">
          {data.categories.map((category) => (
            <button
              key={category.id}
              className="px-6 py-3 bg-primary text-white rounded-full text-sm font-medium hover:bg-secondary transition-colors"
            >
              {category.name}
            </button>
          ))}
        </div>
      </div>
    </section>
  );
}