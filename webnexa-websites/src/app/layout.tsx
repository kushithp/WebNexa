import './globals.css';
import type { Metadata } from 'next';

export const metadata: Metadata = {
  title: 'WebNexa - Restaurant Website',
  description: 'Professional restaurant website powered by WebNexa',
};

export default function RootLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return (
    <html lang="en">
      <body className="bg-light text-primary font-sans antialiased">{children}</body>
    </html>
  );
}