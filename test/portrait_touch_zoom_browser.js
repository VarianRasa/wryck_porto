// Run against a local Firebase-off web build with Playwright page.addScriptTag.
window.testTouchZoomPolicy = async () => {
  const viewport = document.querySelector('meta[flt-viewport]');
  const scroller = [...document.querySelectorAll('flt-semantics[role="group"]')]
    .find((element) => element.scrollHeight > element.clientHeight + 200);
  if (!viewport || !scroller) {
    throw new Error('Flutter viewport or semantic page scroller is unavailable');
  }

  const viewportContent = [...document.querySelectorAll('meta[name="viewport"]')]
    .map((tag) => tag.content);
  const scaleEnabled = viewportContent.some((content) =>
    /maximum-scale=5/.test(content) && /user-scalable=yes/.test(content));
  const scrollerTouchAction = getComputedStyle(scroller).touchAction;
  if (!scaleEnabled) throw new Error(`Pinch zoom is disabled: ${viewportContent.join('; ')}`);
  if (scrollerTouchAction !== 'pan-y pinch-zoom') {
    throw new Error(`Expected pan-y pinch-zoom on Flutter scroller, got ${scrollerTouchAction}`);
  }

  return {
    viewportContent,
    scrollerTouchAction,
    scrollerReady: scroller.scrollHeight > scroller.clientHeight + 200,
    initialScroll: scroller.scrollTop,
  };
};
