import { createGetUrl } from 'fumadocs-core/source';

export const appName = 'Aspire 7 A715-59G EFI';
export const docsRoute = '/docs';
export const docsImageRoute = '/og/docs';

export const gitConfig = {
  user: 'ZarXD',
  repo: 'Acer-Aspire-7-A715-59G-Hackintosh-EFI',
  branch: 'main',
};

export const basePath =
  process.env.NODE_ENV === 'production'
    ? '/Acer-Aspire-7-A715-59G-Hackintosh-EFI'
    : '';

const getImageUrl = createGetUrl(docsImageRoute);

export function getPageImageUrl(page: { slugs: string[]; locale?: string }) {
  const segments = [...page.slugs, 'image.png'];

  return { segments, url: getImageUrl(segments, page.locale) };
}
