import './globals.css';
import type { Metadata } from 'next';

export const metadata: Metadata = {
  title: 'WebNexa Admin',
  description: 'Admin dashboard for WebNexa SaaS platform',
};

export default function RootLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return (
    <html lang="en">
      <body className="bg-primary/10 text-primary font-sans antialiased min-h-screen">{children}</body>
    </html>
  );
}