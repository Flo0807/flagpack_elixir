import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import test from "node:test";
import vm from "node:vm";

const source = readFileSync(new URL("../tmp/pages/analytics.js", import.meta.url), "utf8");
const endpoint = "https://plausible.farens.me/api/event";

function loadAnalytics({
  origin = "https://flagpack.dev",
  canonical = "https://flagpack.dev/docs/",
  visibility = "visible",
  doNotTrack = "0",
  globalPrivacyControl = false,
} = {}) {
  const calls = [];
  const listeners = new Map();
  const document = {
    visibilityState: visibility,
    querySelector(selector) {
      assert.equal(selector, 'link[rel="canonical"]');
      return { href: canonical };
    },
    addEventListener(name, callback) {
      listeners.set(name, callback);
    },
    removeEventListener(name, callback) {
      if (listeners.get(name) === callback) listeners.delete(name);
    },
    dispatch(name, event) {
      listeners.get(name)?.(event);
    },
  };
  const context = {
    document,
    window: {},
    location: { origin, href: `${origin}/docs/?utm_source=ignored#section` },
    navigator: { doNotTrack, globalPrivacyControl },
    fetch(url, options) {
      calls.push({ url, options });
      return Promise.resolve({ ok: true });
    },
  };

  vm.runInNewContext(source, context, { filename: "tmp/pages/analytics.js" });
  return { calls, document, stats: context.window.flagpackStats };
}

function readPayload(call) {
  return JSON.parse(call.options.body);
}

test("posts one canonical pageview without identifiers or referrer metadata", () => {
  const { calls } = loadAnalytics();

  assert.equal(calls.length, 1);
  assert.equal(calls[0].url, endpoint);
  assert.equal(calls[0].options.method, "POST");
  assert.equal(calls[0].options.credentials, "omit");
  assert.equal(calls[0].options.referrerPolicy, "no-referrer");
  assert.deepEqual(readPayload(calls[0]), {
    name: "pageview",
    domain: "flagpack.dev",
    url: "https://flagpack.dev/docs/",
  });
});

test("does not track a non-production origin", () => {
  const { calls, stats } = loadAnalytics({ origin: "http://localhost:4180" });
  assert.equal(stats, undefined);

  assert.deepEqual(calls, []);
});

test("respects Do Not Track and Global Privacy Control", () => {
  assert.deepEqual(loadAnalytics({ doNotTrack: "1" }).calls, []);
  assert.deepEqual(loadAnalytics({ globalPrivacyControl: true }).calls, []);
});

test("waits for visibility and sends the first pageview only once", () => {
  const { calls, document } = loadAnalytics({ visibility: "hidden" });

  assert.equal(calls.length, 0);
  document.dispatch("visibilitychange");
  assert.equal(calls.length, 0);
  document.visibilityState = "visible";
  document.dispatch("visibilitychange");
  document.dispatch("visibilitychange");
  assert.equal(calls.length, 1);
});

test("uses catalog codes and result categories for searches and previews", () => {
  const { calls, stats } = loadAnalytics();
  const flag = { asset: "DEU", name: "Germany" };
  stats.search(flag, 1);
  stats.search(undefined, 4);
  stats.search(undefined, 0);
  stats.preview(flag);
  assert.deepEqual(calls.slice(1).map(readPayload).map(({ name, props }) => [name, props]), [
    ["Flag Search", { flag: "DEU" }],
    ["Flag Search", { flag: "multiple" }],
    ["Flag Search", { flag: "none" }],
    ["Flag Preview", { flag: "DEU" }],
  ]);
});

test("never sends free text or arbitrary playground values", () => {
  const { calls, stats } = loadAnalytics();
  stats.playground(undefined, { id: "try-code", value: "private" });
  stats.playground({ asset: "JPN" }, { name: "shape", value: "circle" });
  stats.playground(undefined, { id: "pixels", value: "12345" });
  stats.playground(undefined, { name: "shape", value: "private" });
  assert.deepEqual(calls.slice(1).map(readPayload).map(({ name, props }) => [name, props]), [
    ["Playground Change", { flag: "unknown", action: "code" }],
    ["Playground Change", { flag: "JPN", action: "shape: circle" }],
    ["Playground Change", { flag: "unknown", action: "custom width" }],
  ]);
});

test("only counts selected clicks and middle-clicks with fixed labels", () => {
  const { calls, document } = loadAnalytics();
  const target = {
    href: "https://flagpack.dev/playground/#private",
    closest: () => target,
    matches: (selector) => selector.includes("#customize"),
  };
  document.dispatch("click", { type: "click", target });
  document.dispatch("auxclick", { type: "auxclick", target, button: 1 });
  document.dispatch("auxclick", { type: "auxclick", target, button: 2 });
  target.matches = () => false;
  document.dispatch("click", { type: "click", target });
  assert.equal(calls.length, 3);
  for (const call of calls.slice(1)) {
    assert.equal(readPayload(call).name, "CTA Click");
    assert.deepEqual(readPayload(call).props, { action: "Style in playground" });
  }
});
