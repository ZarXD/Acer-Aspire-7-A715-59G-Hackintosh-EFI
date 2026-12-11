import Link from 'next/link';
import {
  Cpu,
  Download,
  BookOpen,
  Wifi,
  Volume2,
  BatteryCharging,
  Sparkles,
  ShieldCheck,
  ArrowRight,
  Monitor,
} from 'lucide-react';
import { basePath, gitConfig } from '@/lib/shared';

const highlights = [
  {
    icon: Monitor,
    title: 'Dual GPU (Iris Xe + RTX 3050)',
    desc: 'Intel Iris Xe 144Hz internal panel via WhateverXe 0.8.7 + NVIDIA RTX 3050 6GB Metal offload with RTD3 D3 Cold power-off.',
  },
  {
    icon: Wifi,
    title: 'Wi-Fi 6, AirDrop & Instant Hotspot',
    desc: 'Intel AX201 with ForbiddenItlwm 0.7.0-beta.3 & BTLEAdvFixup 0.9.12 — Pure P2P AirDrop and Instant Hotspot working.',
  },
  {
    icon: Volume2,
    title: 'Realtek ALC256 + ComboJack',
    desc: 'Speakers, internal mic, 3.5mm auto-switching + headset mic via SimpleHDA + AppleALC (layout-id 13) + Lilu 32 KB patch.',
  },
  {
    icon: BatteryCharging,
    title: 'Clevo EC, Fans, RGB & FlexiCharger',
    desc: 'Custom SMCSuperIO + patched SMCBatteryManager (ACPI 0x81 fix) + ClevoSense-macOS for fan curves, RGB, and 60–100% charge limits.',
  },
  {
    icon: ShieldCheck,
    title: 'AMFI Enabled & Native TCC',
    desc: 'Full macOS Privacy/TCC prompts and Widevine DRM via NMLibVal, NMAppFree, and AMFIPass — no amfi_get_out_of_my_way=1.',
  },
  {
    icon: Cpu,
    title: 'Hybrid 13th-Gen Raptor Lake',
    desc: 'i5-13420H (4P + 4E, 12 threads) with IntelHybridCores (hcmode=4), HybridPM, and OpenCore 1.0.9.',
  },
];

export default function HomePage() {
  const releaseUrl = `https://github.com/${gitConfig.user}/${gitConfig.repo}/releases/latest`;

  return (
    <main className="flex flex-col items-center px-6 py-16 md:py-24 max-w-6xl mx-auto w-full">
      <div className="inline-flex items-center gap-2 rounded-full border border-fd-border bg-fd-card px-3.5 py-1.5 text-xs font-medium text-fd-muted-foreground mb-6">
        <Sparkles className="size-3.5 text-fd-primary" />
        <span>macOS Tahoe 26.7.2 (25G332) · OpenCore 1.0.9</span>
      </div>

      <h1 className="text-4xl md:text-6xl font-bold tracking-tight text-center max-w-4xl leading-tight mb-6">
        Acer Aspire 7 A715-59G{' '}
        <span className="text-fd-primary">Hackintosh EFI</span>
      </h1>

      <p className="text-base md:text-lg text-fd-muted-foreground text-center max-w-2xl mb-10 leading-relaxed">
        Complete OpenCore EFI, custom kernel patches, ACPI tables, and post-install
        documentation for the Clevo ODM <code className="text-fd-foreground font-mono text-sm">Kelilu_RTH</code>{' '}
        (Intel Core i5-13420H, Iris Xe 144Hz, RTX 3050 6GB).
      </p>

      <div className="flex flex-wrap items-center justify-center gap-3 mb-16">
        <Link
          href="/docs"
          className="inline-flex items-center gap-2 rounded-full bg-fd-primary px-6 py-3 text-sm font-semibold text-fd-primary-foreground shadow-sm hover:opacity-90 transition"
        >
          <BookOpen className="size-4" />
          Read the Docs
          <ArrowRight className="size-4" />
        </Link>
        <a
          href={releaseUrl}
          target="_blank"
          rel="noreferrer"
          className="inline-flex items-center gap-2 rounded-full border border-fd-border bg-fd-card px-6 py-3 text-sm font-semibold text-fd-foreground hover:bg-fd-accent transition"
        >
          <Download className="size-4" />
          Download Latest EFI
        </a>
      </div>

      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4 w-full mb-16">
        {highlights.map((item) => {
          const Icon = item.icon;
          return (
            <div
              key={item.title}
              className="rounded-2xl border border-fd-border bg-fd-card p-6 flex flex-col gap-3 hover:border-fd-primary/40 transition"
            >
              <div className="size-9 rounded-lg bg-fd-primary/10 text-fd-primary flex items-center justify-center">
                <Icon className="size-5" />
              </div>
              <h2 className="text-base font-semibold">{item.title}</h2>
              <p className="text-sm text-fd-muted-foreground leading-relaxed">
                {item.desc}
              </p>
            </div>
          );
        })}
      </div>

      <div className="w-full rounded-2xl border border-fd-border bg-fd-card overflow-hidden">
        <div className="px-6 py-4 border-b border-fd-border flex items-center justify-between">
          <span className="text-sm font-semibold">Verified on Real Hardware</span>
          <span className="text-xs text-fd-muted-foreground font-mono">
            MacBookPro16,2 · i5-13420H · Iris Xe + RTX 3050 6GB
          </span>
        </div>
        <div className="grid grid-cols-1 md:grid-cols-2 gap-4 p-6">
          <figure className="flex flex-col gap-2">
            <img
              src={`${basePath}/images/about-this-mac.png`}
              alt="About This Mac on Acer Aspire 7 A715-59G"
              className="rounded-xl border border-fd-border w-full object-cover"
            />
            <figcaption className="text-xs text-fd-muted-foreground text-center">
              macOS Tahoe on Acer Aspire 7 A715-59G
            </figcaption>
          </figure>
          <figure className="flex flex-col gap-2">
            <img
              src={`${basePath}/images/opencore-bootpicker.png`}
              alt="OpenCore Boot Picker"
              className="rounded-xl border border-fd-border w-full object-cover"
            />
            <figcaption className="text-xs text-fd-muted-foreground text-center">
              OpenCore 1.0.9 Boot Picker (macOS + Windows 11 dual-boot)
            </figcaption>
          </figure>
        </div>
      </div>
    </main>
  );
}
