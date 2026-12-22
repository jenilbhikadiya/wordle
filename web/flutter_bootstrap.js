{{flutter_js}}
{{flutter_build_config}}

// Same as Flutter's default bootstrap, plus it fades out the loading
// screen in index.html once the app has drawn.
_flutter.loader.load({
  onEntrypointLoaded: async function (engineInitializer) {
    const appRunner = await engineInitializer.initializeEngine();
    await appRunner.runApp();
    const splash = document.getElementById('splash');
    if (splash) {
      splash.style.opacity = '0';
      setTimeout(() => splash.remove(), 300);
    }
  },
});
