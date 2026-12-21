"use strict";

const $ = (selector) => document.querySelector(selector);
const { flags, version } = window.FLAGPACK;
const gallery = $("#flags");
const input = $("#search");
const filter = $("#type");
const dialog = $("dialog");
const docs = $("#docs");
const sections = [...docs.querySelectorAll("section")];
const theme = $("#theme");
const toast = $("#toast");
const icon = (name) => '<svg aria-hidden="true"><use href="#i-' + name + '"/></svg>';
const assetPath = (flag) => "flags/" + flag.asset + ".svg";
const component = (flag) => "<Flagpack." + flag.component + " />";
const dynamic = (code) => '<Flagpack.flag code="' + code + '" />';
let selected;
let returnFocus;
let toastTimeout;

function setTheme(dark) {
  document.documentElement.dataset.theme = dark ? "dark" : "light";
  theme.innerHTML = icon(dark ? "sun" : "moon");
  theme.title = "Switch to " + (dark ? "light" : "dark") + " mode";
  theme.setAttribute("aria-label", theme.title);
}
setTheme(document.documentElement.dataset.theme === "dark");
theme.onclick = () => {
  setTheme(document.documentElement.dataset.theme !== "dark");
  try {
    localStorage.setItem("flagpack-theme", document.documentElement.dataset.theme);
  } catch {}
};

async function copy(text, button) {
  try {
    await navigator.clipboard.writeText(text);
  } catch {
    // Also support file previews and browsers that block the Clipboard API.
    const field = document.createElement("textarea");
    field.value = text;
    field.style.cssText = "position:fixed;opacity:0;top:0";
    (dialog.open ? dialog : document.body).append(field);
    field.select();
    const copied = document.execCommand("copy");
    field.remove();
    button.focus({ preventScroll: true });
    if (!copied) {
      window.prompt("Copy this text", text);
      return;
    }
  }
  const glyph = button.querySelector("use");
  glyph.setAttribute("href", "#i-check");
  clearTimeout(button.flash);
  button.flash = setTimeout(() => glyph.setAttribute("href", "#i-copy"), 1500);
  clearTimeout(toastTimeout);
  (dialog.open ? dialog : document.body).append(toast);
  toast.textContent = "Copied to clipboard";
  toastTimeout = setTimeout(() => (toast.textContent = ""), 1600);
}

function copyButton(text, label) {
  const button = document.createElement("button");
  button.className = "icon copy";
  button.title = label;
  button.setAttribute("aria-label", label);
  button.innerHTML = icon("copy");
  button.onclick = () => copy(typeof text === "function" ? text() : text, button);
  return button;
}

$(".version").textContent = "v" + version;
$(".version").href += "/tag/" + version;
$("#total").textContent = flags.length;
const install = $("#install");
install.querySelector("code").textContent = '{:flagpack, "~> ' + version + '"}';
install.onclick = () => copy(install.textContent, install);
for (const pre of docs.querySelectorAll("pre")) {
  const box = document.createElement("div");
  box.className = "block";
  pre.replaceWith(box);
  box.append(
    pre,
    copyButton(() => pre.textContent.trimEnd(), "Copy example"),
  );
}

// Keep the interactive example restricted to identifier characters so its
// generated HEEx can be pasted as a literal, even with arbitrary form input.
const example = $("#try-code");
const fallback = $("#try-fallback");
const lab = $("#playground");
const exampleInputs = $("#example-input");
const exampleParent = exampleInputs.parentElement;
const stage = $("#lab-stage");
const pixels = $("#pixels");
const slider = $("#width-slider");
const previewFlag = new Image();
previewFlag.alt = "";
const previewGlobe = $("#globe").cloneNode(true);
previewGlobe.removeAttribute("id");
const wrapper = document.createElement("div");

function updateStyles({ match, valid, value, message }) {
  const shape = $('[name="shape"]:checked').value;
  const size = $('[name="size"]:checked').value;
  const custom = size === "px";
  const circle = shape === "circle";
  const rounded = !circle && $("#rounded").checked;
  const border = $("#border").checked;
  const shadow = $("#shadow").checked;
  const wrap = $("#wrapper").checked;
  const hasSize = !custom || (Number.isSafeInteger(pixels.valueAsNumber) && pixels.validity.valid);
  const width = custom ? pixels.valueAsNumber + "px" : { sm: "1.5rem", md: "2rem", lg: "3rem" }[size];
  $("#custom-size").hidden = !custom;
  $("#rounded").disabled = circle;
  $("#shape-note").textContent =
    shape === "rect"
      ? "The original 4:3 artwork fits without cropping."
      : circle
        ? "Circles crop the sides and clip the outer shadow."
        : "Squares crop both sides of the flag equally.";
  $("#lab-name").textContent = hasSize ? message : "Enter a positive whole number of pixels.";
  const showArt = valid && hasSize && (match || fallback.value === "globe");
  stage.hidden = !showArt;
  const art = match ? previewFlag : previewGlobe;
  if (valid && match && art.getAttribute("src") !== assetPath(match)) art.src = assetPath(match);
  previewGlobe.setAttribute("preserveAspectRatio", shape === "rect" ? "xMidYMid meet" : "xMidYMid slice");
  // Mirror the sizing and centered crop in Flagpack.Presentation.
  // External flag SVGs use object-fit; the inline globe uses preserveAspectRatio.
  if (showArt) {
    Object.assign(art.style, {
      width,
      height: shape === "rect" ? "auto" : width,
      borderRadius: circle ? "50%" : rounded ? "0.375rem" : "",
      border: border ? "1px solid rgba(0,0,0,0.16)" : "",
      boxShadow: shadow ? "0 1px 3px rgba(0,0,0,0.18)" : "",
      clipPath: circle ? "circle(50% at 50% 50%)" : "",
    });
    if (wrap && wrapper.firstChild !== art) wrapper.replaceChildren(art);
    const host = wrap ? wrapper : art;
    if (stage.firstChild !== host) stage.replaceChildren(host);
  } else {
    stage.replaceChildren();
  }
  $("#dimensions").textContent = showArt ? (wrap ? "div › svg" : "svg") + " · " + width : "";
  $("#copy-style").disabled = !valid || !hasSize;
  const effects = [rounded && "rounded", border && "border", shadow && "shadow", !wrap && "wrapper={false}"]
    .filter(Boolean)
    .join(" ");
  const lines = [
    'code="' + value + '" fallback={:' + fallback.value + "}",
    "shape={:" + shape + "} size={" + (custom ? pixels.valueAsNumber : ":" + size) + "}",
    effects,
  ].filter(Boolean);
  $("#style-snippet").textContent =
    valid && hasSize ? "<Flagpack.flag\n  " + lines.join("\n  ") + "\n/>" : "";
}
$("#copy-style").onclick = (event) => copy($("#style-snippet").textContent, event.currentTarget);
for (const swatch of document.querySelectorAll(".swatches button")) {
  swatch.onclick = () => {
    stage.dataset.bg = swatch.dataset.bg;
    for (const button of swatch.parentElement.children)
      button.setAttribute("aria-pressed", button === swatch);
  };
}
$(".style-controls").oninput = (event) => {
  if (event.target === slider) pixels.value = slider.value;
  if (event.target === pixels && pixels.validity.valid) slider.value = pixels.value;
  updateExample();
};
$("#reset-styles").onclick = () => {
  for (const field of document.querySelectorAll(".style-controls input")) {
    if (field.type === "radio" || field.type === "checkbox") field.checked = field.defaultChecked;
    else field.value = field.defaultValue;
  }
  updateExample();
};

function updateExample() {
  const value = example.value.trim();
  const valid = /^[a-zA-Z0-9_-]*$/.test(value);
  example.setCustomValidity(valid ? "" : "Use letters, digits, hyphens or underscores.");
  const key = value.toUpperCase().replaceAll("_", "-");
  const match = flags.find((f) => [f.asset, f.alpha2, f.numeric].includes(key === "KN-SK" ? "KN" : key));
  const image = $("#live-flag");
  image.hidden = !match;
  if (match) image.src = assetPath(match);
  const messages = { globe: "Globe fallback", empty: "No output", raise: "ArgumentError" };
  $("#globe").style.display = valid && !match && fallback.value === "globe" ? "block" : "none";
  const message = valid ? match?.name || messages[fallback.value] : example.validationMessage;
  $("#live-label").textContent = message;
  if (!lab.hidden) updateStyles({ match, valid, value, message });
  $("#live-code").closest(".block").hidden = !valid;
  $("#live-code").textContent = '<Flagpack.flag code="' + value + '" fallback={:' + fallback.value + "} />";
}
example.oninput = updateExample;
fallback.onchange = updateExample;
for (const sample of document.querySelectorAll(".samples button")) {
  sample.onclick = () => {
    example.value = sample.textContent;
    updateExample();
  };
}
updateExample();

function card(flag) {
  const item = document.createElement("div");
  item.className = "flag";
  const open = document.createElement("button");
  open.className = "flag-main";
  const image = new Image(72, 54);
  image.alt = "";
  image.loading = "lazy";
  image.src = assetPath(flag);
  const title = document.createElement("strong");
  title.textContent = flag.name;
  const codes = document.createElement("small");
  for (const code of [flag.alpha2, flag.asset, flag.numeric].filter(Boolean)) {
    const span = document.createElement("span");
    span.textContent = code;
    if (code === flag.numeric) span.className = "numeric";
    codes.append(span);
  }
  open.append(image, title, codes);
  open.onclick = () => {
    returnFocus = open;
    history.pushState({ fromGallery: true }, "", "#flag/" + flag.component);
    preview(flag);
  };
  item.append(open, copyButton(component(flag), "Copy " + flag.name + " HEEx"));
  return item;
}

const normalize = (text) =>
  text.toLowerCase().normalize("NFD").replace(/\p{M}/gu, "").replaceAll("_", "-").trim();
const aliases = {
  GB: ["UK", "Britain"],
  US: ["USA", "United States"],
  KR: ["South Korea"],
  KP: ["North Korea"],
  KN: ["KN-SK"],
  TR: ["Turkey"],
};
const entries = [...flags]
  .sort((a, b) => a.name.localeCompare(b.name, "en"))
  .map((flag) => {
    const codes = [flag.alpha2, flag.asset, flag.numeric, ...(aliases[flag.alpha2] || [])]
      .filter(Boolean)
      .map(normalize);
    return { flag, codes, name: normalize(flag.name), node: card(flag) };
  });

function updateGallery() {
  let query = normalize(input.value);
  if (/^\d{1,3}$/.test(query)) query = query.padStart(3, "0");
  const matches = [];
  for (const entry of entries) {
    if (filter.value !== "all" && filter.value !== entry.flag.kind) continue;
    const rank = entry.codes.includes(query)
      ? 0
      : entry.name.startsWith(query)
        ? 1
        : entry.name.includes(query) || entry.codes.some((code) => code.includes(query))
          ? 2
          : 3;
    if (rank < 3) matches.push({ rank, node: entry.node });
  }
  matches.sort((a, b) => a.rank - b.rank);
  gallery.replaceChildren(...matches.map((match) => match.node));
  gallery.hidden = !matches.length;
  $(".empty").hidden = !!matches.length;
  $("#clear").hidden = !input.value;
  const status = $("#count");
  status.classList.toggle("sr", (!query && filter.value === "all") || !matches.length);
  status.textContent = matches.length + (matches.length === 1 ? " flag" : " flags");
}
input.oninput = updateGallery;
filter.onchange = updateGallery;
$("#clear").onclick = () => {
  input.value = "";
  updateGallery();
  input.focus();
};
$("#reset").onclick = () => {
  filter.value = "all";
  $("#clear").click();
};
for (const id of ["grid", "list"]) {
  $("#" + id).onclick = () => {
    gallery.classList.toggle("list", id === "list");
    $("#grid").setAttribute("aria-pressed", id === "grid");
    $("#list").setAttribute("aria-pressed", id === "list");
  };
}
updateGallery();

function setUsage(isDynamic) {
  $("#static").setAttribute("aria-pressed", !isDynamic);
  $("#dynamic-code").setAttribute("aria-pressed", isDynamic);
  $("#code-format").hidden = !isDynamic || !selected.alpha2;
  $("#customize").href =
    "#playground/" +
    (isDynamic ? selected[$("#format").value] || selected.asset : selected.alpha2 || selected.asset);
  $("#snippet").textContent = isDynamic
    ? dynamic(selected[$("#format").value] || selected.asset)
    : component(selected);
}
function preview(flag) {
  selected = flag;
  $("#name").textContent = flag.name;
  $("#preview-flag").src = assetPath(flag);
  $("#asset").href = assetPath(flag);
  const fields = flag.alpha2
    ? [
        ["Alpha-2", flag.alpha2],
        ["Alpha-3", flag.alpha3],
        ["Numeric", flag.numeric],
      ]
    : [
        ["Code", flag.asset],
        ["Type", flag.kind === "regional" ? "Regional" : "Special"],
      ];
  $("#codes").replaceChildren(
    ...fields.map(([key, value]) => {
      const group = document.createElement("div");
      const term = document.createElement("dt");
      const data = document.createElement("dd");
      term.textContent = key;
      data.textContent = value;
      group.append(term, data);
      return group;
    }),
  );
  $("#format").value = "alpha2";
  setUsage(false);
  if (!dialog.open) dialog.showModal();
}
$("#format").onchange = () => setUsage(true);
$("#static").onclick = () => setUsage(false);
$("#dynamic-code").onclick = () => setUsage(true);
$("#copy").onclick = (event) => copy($("#snippet").textContent, event.currentTarget);
function dismiss() {
  if (history.state?.fromGallery) history.back();
  else {
    history.replaceState(null, "", "#gallery");
    route();
  }
}
$("#close").onclick = dismiss;
dialog.oncancel = (event) => {
  event.preventDefault();
  dismiss();
};
dialog.onclick = (event) => {
  if (event.target === dialog) dismiss();
};

function scrollUpdate() {
  $("#up").hidden = !$("#gallery").hidden || window.scrollY < 720;
  if (docs.hidden) return;
  const active =
    sections.filter((section) => section.getBoundingClientRect().top <= 130).pop() || sections[0];
  const bottom = window.scrollY + innerHeight >= document.documentElement.scrollHeight - 2;
  const current = bottom ? sections.at(-1) : active;
  for (const link of $("aside").querySelectorAll("a")) {
    if (link.hash === "#" + current.id) link.setAttribute("aria-current", "location");
    else link.removeAttribute("aria-current");
  }
}

function route() {
  const hash = location.hash.slice(1);
  const section = sections.find((s) => s.id === hash);
  const showGuide = hash === "docs" || !!section;
  const flag = flags.find((f) => "flag/" + f.component === hash);
  const showLab = hash === "playground" || hash.startsWith("playground/");
  const wasOpen = dialog.open;
  if (wasOpen && !flag) {
    dialog.close();
    returnFocus?.focus({ preventScroll: true });
  }
  docs.hidden = !showGuide;
  lab.hidden = !showLab;
  $("#gallery").hidden = showGuide || showLab;
  if (showLab) {
    $("#lab-input").append(exampleInputs);
    const code = hash.split("/")[1];
    if (code && /^[a-zA-Z0-9_-]{1,24}$/.test(code)) example.value = code;
    updateExample();
  } else if (exampleInputs.parentElement !== exampleParent) {
    exampleParent.prepend(exampleInputs);
    updateExample();
  }
  $(".bar nav [aria-current]")?.removeAttribute("aria-current");
  $(showLab ? "#lab-link" : showGuide ? "#docs-link" : "#gallery-link").setAttribute("aria-current", "page");
  $(".skip").href = showLab ? "#playground" : showGuide ? "#installation" : "#search-area";
  $(".skip").textContent = showLab
    ? "Skip to playground"
    : showGuide
      ? "Skip to documentation"
      : "Skip to search";
  document.title =
    (showLab ? "Playground" : showGuide ? "Documentation" : flag?.name || "Flags for Phoenix") +
    " · Flagpack";
  if (flag) preview(flag);
  else if (hash === "search-area") input.focus();
  else if (section) section.scrollIntoView();
  else if (!wasOpen || showGuide || showLab) window.scrollTo(0, 0);
  scrollUpdate();
}
$("#up").onclick = () => {
  $("#search-area").scrollIntoView();
  input.focus({ preventScroll: true });
};
document.addEventListener("keydown", (event) => {
  if (
    $("#gallery").hidden ||
    dialog.open ||
    event.metaKey ||
    event.ctrlKey ||
    event.altKey ||
    event.target === input
  )
    return;
  if (event.key === "/") {
    event.preventDefault();
    $("#search-area").scrollIntoView();
    input.focus({ preventScroll: true });
  }
});
window.addEventListener("hashchange", route);
window.addEventListener("scroll", scrollUpdate, { passive: true });
route();
