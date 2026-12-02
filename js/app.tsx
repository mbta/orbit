// runs initialization during import
import "./telemetry";
import "./phoenix.js";
import { App } from "./components/app.js";
import { initColorScheme } from "./util/colorScheme";
import { createRoot } from "react-dom/client";

["scrollTo", "scrollBy"].forEach((fn) => {
  const orig = window[fn];
  console.log("REPLACING FOR", fn);
  window[fn] = function (...args) {
    console.trace(`window.${fn} called with:`, args);
    return orig.apply(this, args);
  };
});

// Trace Element.prototype.scrollIntoView
const origScrollIntoView = Element.prototype.scrollIntoView;
Element.prototype.scrollIntoView = function (...args) {
  console.trace("scrollIntoView called on:", this, args);
  return origScrollIntoView.apply(this, args);
};

// Trace Element.prototype.scrp;;
const origScroll = Element.prototype.scroll;
Element.prototype.scroll = function (...args) {
  console.trace("scroll called on:", this, args);
  return origScroll.apply(this, args);
};

// Trace focus() calls (often causes unexpected page jumps)
const origFocus = HTMLElement.prototype.focus;
HTMLElement.prototype.focus = function (...args) {
  console.trace("focus() called on:", this);
  return origFocus.apply(this, args);
};

// eslint-disable-next-line @typescript-eslint/no-non-null-assertion
const root = createRoot(document.getElementById("app")!);
initColorScheme();
root.render(<App />);
