import type { Metadata, Viewport } from "next";
import { Footer, Header } from "@/components/Chrome";
import { StyleRegistry } from "@/components/StyleRegistry";
import "./globals.css";
export const metadata: Metadata = { metadataBase: new URL("https://alif.avyron.cloud"), title: { default: "ALIF: proof you can check", template: "%s | ALIF" }, description: "A test network for mathematical proof: mining, science bounties and proof checking.", icons: "/brand/alif-logo.svg", openGraph: { images: "/brand/alif-logo-1024.png" } };
export const viewport: Viewport = { themeColor: "#070b16" };
export default function Layout({ children }: { children: React.ReactNode }) {
  return <html lang="en"><body><StyleRegistry><Header /><main>{children}</main><Footer /></StyleRegistry></body></html>;
}
