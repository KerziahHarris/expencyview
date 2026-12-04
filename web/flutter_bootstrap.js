{{flutter_js}}
{{flutter_build_config}}

// Draw the app inside #app (which sits inside the phone's safe area) instead
// of the whole window, so nothing ends up under the status bar, the iPhone
// swipe bar or Android's navigation buttons.
_flutter.loader.load({
  onEntrypointLoaded: async function (engineInitializer) {
    const appRunner = await engineInitializer.initializeEngine({
      hostElement: document.getElementById('app'),
    });
    await appRunner.runApp();
  },
});
