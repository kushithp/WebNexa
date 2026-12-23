import type { Metadata } from 'next';

export const metadata: Metadata = {
  title: 'WebNexa Admin Dashboard',
  description: 'Admin dashboard for managing the WebNexa platform',
};

export default function DashboardPage() {
  return (
    <main className="min-h-screen bg-primary/10 p-8">
      <div className="max-w-7xl mx-auto">
        <h1 className="text-4xl font-bold text-primary mb-6">
          WebNexa Admin Dashboard
        </h1>

        <div className="grid grid-cols-1 md:grid-cols-3 gap-6 mb-8">
          <div className="bg-white rounded-xl p-6 border border-gray-200">
            <div className="text-3xl font-bold text-primary">1,234</div>
            <div className="text-gray-600 text-sm mt-2">Total Businesses</div>
          </div>
          <div className="bg-white rounded-xl p-6 border border-gray-200">
            <div className="text-3xl font-bold text-success">892</div>
            <div className="text-gray-600 text-sm mt-2">Active</div>
          </div>
          <div className="bg-white rounded-xl p-6 border border-gray-200">
            <div className="text-3xl font-bold text-warning">142</div>
            <div className="text-gray-600 text-sm mt-2">Suspended</div>
          </div>
        </div>

        <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
          {/* Business Management Card */}
          <div className="bg-white rounded-xl p-6 border border-gray-200">
            <h2 className="text-xl font-medium text-primary mb-4">Business Management</h2>
            <p className="text-gray-600 mb-4">
              View and manage all registered businesses on the platform.
            </p>
            <button className="w-full bg-primary text-white py-3 rounded-full text-semibold hover:bg-secondary transition-colors">
              Manage Businesses
            </button>
          </div>

          {/* Subscription Management Card */}
          <div className="bg-white rounded-xl p-6 border border-gray-200">
            <h2 className="text-xl font-medium text-primary mb-4">Subscription Management</h2>
            <p className="text-gray-600 mb-4">
              Create and manage subscription plans for businesses.
            </p>
            <button className="w-full bg-primary text-white py-3 rounded-full text-semibold hover:bg-secondary transition-colors">
              Manage Subscriptions
            </button>
          </div>

          {/* Platform Analytics Card */}
          <div className="bg-white rounded-xl p-6 border border-gray-200">
            <h2 className="text-xl font-medium text-primary mb-4">Platform Analytics</h2>
            <p className="text-gray-600 mb-4">
              View overall platform analytics and activity.
            </p>
            <button className="w-full bg-primary text-white py-3 rounded-full text-semibold hover:bg-secondary transition-colors">
              View Analytics
            </button>
          </div>
        </div>
      </div>
    </main>
  );
}