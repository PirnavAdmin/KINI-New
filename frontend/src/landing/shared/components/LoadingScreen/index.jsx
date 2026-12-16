import { useEffect } from "react";

/*
 * KINI preloader controller for the public landing pages.
 *
 * The loader itself (logo, rotating ring, progress bar and dots, as on kiniedx.com) is plain HTML in
 * index.html, so it is on screen before this app's JavaScript has loaded. This component hides it as soon
 * as the landing page is ready, instead of the fixed 2.4 s the old in-app loader waited:
 *   1. the page's content has rendered (lazy page chunks loaded),
 *   2. the web fonts and the images visible in the first screen (the hero photo) have loaded.
 * index.html still closes it after 5 s at the latest, or offers a reload if the app never started.
 * It runs once per page load: later navigation inside the site never shows it again.
 */

// Counted from when the visitor opened the page; index.html's 5 s limit stays the last resort.
const MAX_WAIT_MS = 4800;

const nextFrame = () => new Promise((resolve) => window.requestAnimationFrame(() => resolve()));

async function waitForContent(deadline) {
  while (!document.querySelector("#main-content, main") && performance.now() < deadline) {
    await nextFrame();
  }
  await nextFrame();
  await nextFrame();
}

function visibleImagesLoaded() {
  const images = [...document.images].filter((img) => {
    if (img.complete || !img.getAttribute("src")) return false;
    const rect = img.getBoundingClientRect();
    return rect.width > 0 && rect.bottom > 0 && rect.top < window.innerHeight;
  });
  return Promise.all(images.map((img) => new Promise((resolve) => {
    img.addEventListener("load", resolve, { once: true });
    img.addEventListener("error", resolve, { once: true });
  })));
}

export default function LoadingScreen() {
  useEffect(() => {
    const preloader = window.kiniPreloader;
    if (!preloader || preloader.isDone()) return undefined;

    let cancelled = false;
    let capTimer = 0;
    const remaining = Math.max(0, MAX_WAIT_MS - performance.now());
    const deadline = performance.now() + remaining;
    const cap = new Promise((resolve) => { capTimer = window.setTimeout(resolve, remaining); });

    (async () => {
      await Promise.race([
        (async () => {
          await waitForContent(deadline);
          await Promise.all([document.fonts?.ready ?? Promise.resolve(), visibleImagesLoaded()]);
        })(),
        cap,
      ]);
      if (!cancelled) preloader.hide();
    })().catch(() => { if (!cancelled) preloader.hide(); });

    return () => {
      cancelled = true;
      window.clearTimeout(capTimer);
    };
  }, []);

  return null;
}
