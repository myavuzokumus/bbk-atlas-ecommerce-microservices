import { getAssetFromKV } from '@cloudflare/kv-asset-handler';

addEventListener('fetch', event => {
  event.respondWith(handleRequest(event));
});

async function handleRequest(event) {
  const request = event.request;
  const url = new URL(request.url);

  // Send request to Atlas API
  // Get domain information from environment variable or use default
  const fullDomain = typeof FULL_DOMAIN !== 'undefined' ? FULL_DOMAIN : 'your-domain.com';
  
  try {
    const response = await fetch(`https://${fullDomain}${url.pathname}${url.search}`, {
      method: request.method,
      headers: request.headers,
      body: request.body
    });

    // Show failover-web if 500+ error
    if (response.status >= 500) {
      return getAssetFromKV(event);
    }

    return response;
  } catch (error) {
    // Show failover-web if network error
    return getAssetFromKV(event);
  }
}
