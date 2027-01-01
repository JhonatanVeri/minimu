import type { NextConfig } from "next";
import createNextIntlPlugin from "next-intl/plugin";
import { PHASE_PRODUCTION_BUILD } from "next/constants";

const withNextIntl = createNextIntlPlugin("./i18n/request.ts");

// La sesión viaja en una cookie propia de la web, así que /api/auth/ pasa por ella
const API = process.env.API_INTERNAL_URL || process.env.NEXT_PUBLIC_API_URL || "http://127.0.0.1:8000/api";

const nextConfig: NextConfig = {
  // Django exige la barra final
  skipTrailingSlashRedirect: true,
  async rewrites() {
    return [{ source: "/api/auth/:path*/", destination: `${API}/auth/:path*/` }];
  },
};

export default function config(phase: string) {
  if (phase === PHASE_PRODUCTION_BUILD && !process.env.NEXT_PUBLIC_API_URL) {
    throw new Error("Falta NEXT_PUBLIC_API_URL: la web publicada apuntaría a tu equipo");
  }
  return withNextIntl(nextConfig);
}
