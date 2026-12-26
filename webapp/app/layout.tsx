import type { Metadata } from "next";
import { Inter } from "next/font/google";
import "./globals.css";

const inter = Inter({ subsets: ["latin"] });

export const metadata: Metadata = {
  title: "Recipedia - Share and Browse Recipes on iOS, Android and Web",
  description: "Recipedia is a cross-platform app for posting and browsing recipes, with a profile for every cook.",
  icons: {
    icon: "/cooking-icon.svg",
    shortcut: "/cooking-icon.svg",
    apple: "/cooking-icon.svg",
  },
};

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  return (
    <html lang="en">
      <body className={inter.className}>{children}</body>
    </html>
  );
}
