import type { Metadata } from 'next';
import React from 'react';

export const metadata: Metadata = {
  title: 'LeaseSeal — Cryptographic Move-In & Deposit Proof',
  description:
    'Tamper-evident move-in and move-out rental condition reports, SHA-256 photo sealing, and statutory deposit protection for tenants, landlords, and hosts.',
};

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="en">
      <body
        style={{
          margin: 0,
          fontFamily:
            "-apple-system, BlinkMacSystemFont, 'Plus Jakarta Sans', 'Segoe UI', Roboto, sans-serif",
          backgroundColor: '#F8F6F1',
          color: '#0F172A',
          lineHeight: 1.6,
        }}
      >
        {children}
      </body>
    </html>
  );
}
