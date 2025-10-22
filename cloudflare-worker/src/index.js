import { getAssetFromKV } from '@cloudflare/kv-asset-handler';

addEventListener('fetch', event => {
  event.respondWith(handleRequest(event));
});

async function handleRequest(event) {
  const request = event.request;
  const url = new URL(request.url);

  // Atlas API'ye istek gönder
  try {
    const response = await fetch(`https://atlas.sc-riber.com${url.pathname}${url.search}`, {
      method: request.method,
      headers: request.headers,
      body: request.body
    });

    // 500+ hata varsa failover-web göster
    if (response.status >= 500) {
      return getAssetFromKV(event);
    }

    return response;
  } catch (error) {
    // Network hatası varsa failover-web göster
    return getAssetFromKV(event);
  }
}
