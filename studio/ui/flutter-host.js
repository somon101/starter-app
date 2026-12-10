// Flutter-превью в карточках: один движок Flutter, по окну (view) на карточку.
// Сборка лежит в previews/flutter/ (делает tools/build-flutter.js или GitHub Actions).
window.StudioFlutter = (() => {
  let app = null;
  let booting = null;
  const views = new Map(); // элемент → id окна

  function boot(base) {
    if (booting) return booting;
    booting = new Promise((resolve, reject) => {
      window.__studioFlutterReady = (flutter) => {
        const cfg = { entrypointBaseUrl: base, assetBase: base, canvasKitBaseUrl: base + 'canvaskit/', canvasKitVariant: 'chromium', renderer: 'canvaskit' };
        flutter.loader.load({
          config: cfg,
          onEntrypointLoaded: async (init) => {
            try {
              const engine = await init.initializeEngine({ ...cfg, multiViewEnabled: true });
              app = await engine.runApp();
              resolve(app);
            } catch (e) { reject(e); }
          },
        }).catch(reject);
      };
      const s = document.createElement('script');
      s.src = base + 'flutter_bootstrap.js';
      s.onerror = () => reject(new Error('Нет сборки Flutter-превью'));
      document.head.append(s);
    });
    booting.catch(() => { booting = null; });
    return booting;
  }

  async function mount(base, el, data) {
    await boot(base);
    if (!el.isConnected || views.has(el)) return;
    views.set(el, app.addView({ hostElement: el, initialData: data }));
  }

  // убрать окна, чьих элементов больше нет на странице (или все)
  function sweep(all) {
    if (!app) return;
    for (const [el, id] of [...views]) {
      if (all || !el.isConnected) { try { app.removeView(id); } catch {} views.delete(el); }
    }
  }

  return { mount, sweep, ready: () => !!app };
})();
