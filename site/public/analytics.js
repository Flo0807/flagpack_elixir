"use strict";

(() => {
  if (location.origin !== "https://flagpack.dev") return;
  if (navigator.doNotTrack === "1" || navigator.globalPrivacyControl === true) return;

  // Only the build-time URL is safe to send. Playground links can contain user input.
  const url = document.querySelector('link[rel="canonical"]').href;
  function send(name, props) {
    fetch("https://plausible.farens.me/api/event", {
      method: "POST",
      credentials: "omit",
      referrerPolicy: "no-referrer",
      keepalive: true,
      body: JSON.stringify({ domain: "flagpack.dev", url, name, props }),
    }).catch(() => {});
  }

  function pageview() {
    if (document.visibilityState !== "visible") return;
    document.removeEventListener("visibilitychange", pageview);
    send("pageview");
  }
  document.addEventListener("visibilitychange", pageview);
  pageview();

  window.flagpackStats = {
    search(match, count) {
      send("Flag Search", { flag: match?.asset ?? (count ? "multiple" : "none") });
    },
    preview(flag) {
      send("Flag Preview", { flag: flag.asset });
    },
    playground(match, control) {
      const flag = match?.asset ?? "unknown";
      const field = control.name || control.id;
      let action;
      if (field === "try-code") action = "code";
      if (field === "try-fallback" && ["globe", "empty", "raise"].includes(control.value))
        action = "fallback: " + control.value;
      if (field === "shape" && ["rect", "circle", "square"].includes(control.value))
        action = "shape: " + control.value;
      if (field === "size" && ["sm", "md", "lg", "px"].includes(control.value))
        action = "size: " + control.value;
      if (field === "pixels" || field === "width-slider") action = "custom width";
      if (["rounded", "shadow", "border", "wrapper"].includes(field))
        action = field + (control.checked ? " on" : " off");
      if (action) send("Playground Change", { flag, action });
    },
  };

  // Send fixed action names, never link targets, button text or clipboard contents.
  const actions = [
    [".actions a.primary", "Get started"],
    ["#install", "Copy dependency"],
    ["#flags .copy, #copy, #copy-style", "Copy HEEx"],
    ["#docs .copy", "Copy example"],
    ["#asset", "Download SVG"],
    ["a[download][href$='catalog.json']", "Download catalog"],
    ["#customize, #try-styles", "Style in playground"],
    ["a[href^='https://github.com/Flo0807/flagpack_elixir']", "GitHub"],
    ["a[href^='https://hex.pm/packages/flagpack']", "Hex"],
    ["a[href^='https://hexdocs.pm/flagpack/']", "HexDocs"],
  ];
  function trackClick(event) {
    const target = event.target.closest("a, button");
    if (!target || (event.type === "auxclick" && (event.button !== 1 || !target.href))) return;
    const match = actions.find(([selector]) => target.matches(selector));
    if (match) send("CTA Click", { action: match[1] });
  }
  document.addEventListener("click", trackClick);
  document.addEventListener("auxclick", trackClick);
})();
