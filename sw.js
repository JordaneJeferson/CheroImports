/* =============================================================================
   Chero Imports Perfumes — Service Worker
   Deixa o catálogo abrir rápido e funcionar com internet ruim.

   Regras:
   - Só mexe em arquivos do próprio site (mesma origem). Chamadas ao Supabase,
     ao Google Fonts e à CDN passam direto, sem cache.
   - Imagens, ícones e o logo: usa o cache primeiro (não mudam de nome).
   - index.html e o resto: busca na rede primeiro e só cai no cache se a rede
     falhar. Assim o preço novo aparece sem precisar limpar nada.

   IMPORTANTE: ao publicar uma mudança no index.html, suba o número da VERSAO
   abaixo. Isso apaga o cache antigo no celular de quem já visitou.
============================================================================= */

const VERSAO = "chero-v1";

const ARQUIVOS_BASE = [
  "./",
  "./index.html",
  "./logo.webp",
  "./manifest.webmanifest",
  "./icon-192.png",
  "./icon-512.png",
];

self.addEventListener("install", (evento) => {
  evento.waitUntil(
    caches.open(VERSAO)
      .then((cache) => cache.addAll(ARQUIVOS_BASE))
      .catch(() => { /* se um arquivo faltar, instala mesmo assim */ })
      .then(() => self.skipWaiting())
  );
});

self.addEventListener("activate", (evento) => {
  evento.waitUntil(
    caches.keys()
      .then((nomes) => Promise.all(
        nomes.filter((n) => n !== VERSAO).map((n) => caches.delete(n))
      ))
      .then(() => self.clients.claim())
  );
});

function ehImagem(requisicao, url) {
  return requisicao.destination === "image" || /\.(webp|png|jpe?g|svg|ico)$/i.test(url.pathname);
}

self.addEventListener("fetch", (evento) => {
  const requisicao = evento.request;
  if (requisicao.method !== "GET") return;

  const url = new URL(requisicao.url);
  if (url.origin !== self.location.origin) return; // Supabase, fontes, CDN

  // Imagens: cache primeiro
  if (ehImagem(requisicao, url)) {
    evento.respondWith(
      caches.match(requisicao).then((emCache) => {
        if (emCache) return emCache;
        return fetch(requisicao).then((resposta) => {
          if (resposta && resposta.ok) {
            const copia = resposta.clone();
            caches.open(VERSAO).then((cache) => cache.put(requisicao, copia));
          }
          return resposta;
        });
      })
    );
    return;
  }

  // Resto: rede primeiro, cache como reserva
  evento.respondWith(
    fetch(requisicao)
      .then((resposta) => {
        if (resposta && resposta.ok) {
          const copia = resposta.clone();
          caches.open(VERSAO).then((cache) => cache.put(requisicao, copia));
        }
        return resposta;
      })
      .catch(() => caches.match(requisicao).then((emCache) => {
        if (emCache) return emCache;
        if (requisicao.mode === "navigate") return caches.match("./index.html");
        return Response.error();
      }))
  );
});
