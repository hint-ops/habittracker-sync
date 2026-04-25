import type { Metadata } from "next";
import { Inter, Noto_Sans_JP } from "next/font/google";
import "./globals.css";
import { ToastProvider } from "@/components/Toast";

const inter = Inter({
  variable: "--font-inter",
  subsets: ["latin"],
});

const noto = Noto_Sans_JP({
  variable: "--font-noto",
  subsets: ["latin"],
  weight: ["300", "400", "500", "600", "700"],
});

export const metadata: Metadata = {
  title: "HabitTracker Web",
  description: "習慣トラッカーのWeb版 - PCで快適に習慣管理",
};

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  return (
    <html lang="ja" className="dark">
      <body className={`${inter.variable} ${noto.variable} antialiased bg-[#0a0a0a] text-gray-100 min-h-screen font-sans`}>
        <ToastProvider>{children}</ToastProvider>
      </body>
    </html>
  );
}
