#!/usr/bin/env python3
"""Validate the static Flagpack discovery artifact without a browser or network."""

from __future__ import annotations

import json
import sys
import xml.etree.ElementTree as ET
from html.parser import HTMLParser
from pathlib import Path
from urllib.parse import unquote, urljoin, urlparse
from urllib.robotparser import RobotFileParser


SITE_ROOT = "https://flagpack.dev/"
DOC_PATHS = ("", "docs/", "playground/", "reference/")
LEGAL_PATHS = ("legal-notice/", "privacy-policy/")
PAGE_PATHS = DOC_PATHS + LEGAL_PATHS
PAGE_FILES = tuple(f"{path}index.html" for path in PAGE_PATHS)


class Document(HTMLParser):
    """Small HTML collector for metadata and link checks."""

    def __init__(self) -> None:
        super().__init__(convert_charrefs=True)
        self.title = ""
        self.description = ""
        self.canonical = ""
        self.og_url = ""
        self.h1: list[str] = []
        self.links: list[str] = []
        self.scripts: list[str] = []
        self.footer_links: list[str] = []
        self._in_footer = False
        self.ids: set[str] = set()
        self.rows: set[str] = set()
        self.images: set[str] = set()
        self.social_image = ""
        self.json_ld: list[str] = []
        self._title = False
        self._h1 = False
        self._script_type = ""
        self._script: list[str] = []
        self._text: list[str] = []

    def handle_starttag(self, tag: str, attrs: list[tuple[str, str | None]]) -> None:
        values = {key.lower(): value or "" for key, value in attrs}
        if tag == "footer":
            self._in_footer = True
        if self._in_footer and tag == "a" and values.get("href"):
            self.footer_links.append(values["href"])
        if element_id := values.get("id"):
            require(element_id not in self.ids, f"duplicate id {element_id}")
            self.ids.add(element_id)
            if tag == "tr":
                self.rows.add(element_id)
        if tag in {"a", "link", "use"} and values.get("href"):
            self.links.append(values["href"])
        if tag in {"img", "script"} and values.get("src"):
            self.links.append(values["src"])
            if tag == "script":
                self.scripts.append(values["src"])
            if tag == "img":
                self.images.add(values["src"].split("/")[-1])
        if tag == "title":
            self._title = True
            self._text = []
        elif tag == "h1":
            self._h1 = True
            self._text = []
        elif tag == "link" and values.get("rel", "").lower() == "canonical":
            self.canonical = values.get("href", "")
        elif tag == "meta":
            prop = values.get("property", "").lower()
            name = values.get("name", "").lower()
            if name == "description":
                self.description = values.get("content", "")
            elif prop == "og:image":
                self.social_image = values.get("content", "")
            elif prop == "og:url":
                self.og_url = values.get("content", "")
        elif tag == "script":
            self._script_type = values.get("type", "").lower()
            self._script = []

    def handle_endtag(self, tag: str) -> None:
        tag = tag.lower()
        if tag == "footer":
            self._in_footer = False
        if tag == "title" and self._title:
            self.title = " ".join("".join(self._text).split())
            self._title = False
        elif tag == "h1" and self._h1:
            text = " ".join("".join(self._text).split())
            if text:
                self.h1.append(text)
            self._h1 = False
        elif tag == "script":
            if self._script_type == "application/ld+json":
                self.json_ld.append("".join(self._script).strip())
            self._script_type = ""
            self._script = []

    def handle_data(self, data: str) -> None:
        if self._title or self._h1:
            self._text.append(data)
        if self._script_type:
            self._script.append(data)


def fail(message: str) -> None:
    raise SystemExit(f"site/check.py: {message}")


def require(condition: bool, message: str) -> None:
    if not condition:
        fail(message)


def page_url(path: str) -> str:
    if path.endswith("index.html"):
        path = path.removesuffix("index.html")
    return urljoin(SITE_ROOT, path)


def target_path(source: str, href: str) -> tuple[str, str]:
    """Resolve an href to a site-relative path and fragment."""

    parsed = urlparse(href)
    require(not parsed.scheme and not parsed.netloc, f"external URL treated as internal: {href}")
    joined = urljoin(page_url(source), href)
    resolved = urlparse(joined)
    require(resolved.netloc == urlparse(SITE_ROOT).netloc, f"link leaves the Pages site: {href}")
    path = unquote(resolved.path)
    prefix = urlparse(SITE_ROOT).path
    require(path.startswith(prefix), f"link leaves the repository path: {href}")
    relative = path.removeprefix(prefix)
    if relative == "":
        relative = "index.html"
    elif relative.endswith("/"):
        relative += "index.html"
    return relative, resolved.fragment


def parse_documents(root: Path) -> dict[str, tuple[Path, Document]]:
    parsed: dict[str, tuple[Path, Document]] = {}
    for path in PAGE_FILES:
        file = root / path
        require(file.is_file(), f"missing page {file}")
        document = Document()
        document.feed(file.read_text(encoding="utf-8"))
        parsed[path] = (file, document)
    return parsed


def check_page_metadata(pages: dict[str, tuple[Path, Document]]) -> None:
    titles: set[str] = set()
    descriptions: set[str] = set()
    for path, (_, document) in pages.items():
        expected = page_url(path)
        require(document.title, f"{path or '/'} has no title")
        require(document.description, f"{path or '/'} has no meta description")
        require(document.canonical == expected, f"{path or '/'} canonical is {document.canonical!r}, expected {expected}")
        require(document.og_url == expected, f"{path or '/'} og:url is {document.og_url!r}, expected {expected}")
        require(document.social_image == SITE_ROOT + "social.png", f"{path} has incorrect social image")
        require(len(document.h1) == 1, f"{path or '/'} has {len(document.h1)} h1 elements")
        require(document.title not in titles, f"duplicate title: {document.title!r}")
        require(document.description not in descriptions, f"duplicate description on {path or '/'}")
        titles.add(document.title)
        descriptions.add(document.description)

        require(document.json_ld, f"{path or '/'} has no JSON-LD")
        for raw in document.json_ld:
            try:
                value = json.loads(raw)
            except json.JSONDecodeError as error:
                fail(f"invalid JSON-LD on {path or '/'}: {error}")
            values = value if isinstance(value, list) else [value]
            require(values and all(isinstance(item, dict) for item in values), f"JSON-LD on {path or '/'} is not an object")
            require(any(item.get("@context") for item in values), f"JSON-LD on {path or '/'} has no @context")


def check_links(root: Path, pages: dict[str, tuple[Path, Document]]) -> None:
    require((root / "social.png").is_file(), "missing social preview")
    for source, (_, document) in pages.items():
        scripts = [urljoin(page_url(source), src) for src in document.scripts]
        require(scripts.count(page_url("analytics.js")) == 1, f"{source} must load analytics.js exactly once")
        footer_urls = {urljoin(page_url(source), link) for link in document.footer_links}
        for legal_path in LEGAL_PATHS:
            require(page_url(legal_path) in footer_urls, f"{source} misses footer link to {legal_path}")
        for href in document.links:
            if href.startswith(SITE_ROOT):
                href = urlparse(href).path
            elif href.startswith(("mailto:", "tel:", "http://", "https://", "//")):
                continue
            target, fragment = target_path(source, href)
            require((root / target).is_file(), f"{source} links to missing {href}")
            if fragment and target in pages:
                # The playground interprets codes in the fragment as input.
                if target == "playground/index.html" and fragment != "playground":
                    continue
                require(fragment in pages[target][1].ids, f"{source} has missing fragment {href}")


def check_robots(root: Path) -> None:
    robots = root / "robots.txt"
    require(robots.is_file(), "missing robots.txt")
    rules = RobotFileParser()
    rules.parse(robots.read_text(encoding="utf-8").splitlines())
    require(rules.site_maps() == [page_url("sitemap.xml")], "robots.txt must advertise the canonical sitemap")
    for path in PAGE_PATHS:
        require(rules.can_fetch("*", page_url(path)), f"robots.txt blocks {page_url(path)}")


def check_sitemap(root: Path) -> None:
    sitemap = root / "sitemap.xml"
    require(sitemap.is_file(), "missing sitemap.xml")
    try:
        tree = ET.parse(sitemap)
    except ET.ParseError as error:
        fail(f"invalid sitemap.xml: {error}")
    locations = {
        element.text.strip()
        for element in tree.iter()
        if element.tag.rsplit("}", 1)[-1] == "loc" and element.text
    }
    expected = {page_url(path) for path in PAGE_PATHS}
    require(locations == expected, f"sitemap URLs differ from pages: expected {expected}, got {locations}")


def check_catalog(root: Path, pages: dict[str, tuple[Path, Document]]) -> None:
    catalog_file = root / "catalog.json"
    require(catalog_file.is_file(), "missing catalog.json")
    try:
        catalog = json.loads(catalog_file.read_text(encoding="utf-8"))
    except json.JSONDecodeError as error:
        fail(f"invalid catalog.json: {error}")
    require(isinstance(catalog, dict), "catalog.json must be an object")
    require(isinstance(catalog.get("version"), str) and catalog["version"], "catalog has no version")
    flags = catalog.get("flags")
    require(isinstance(flags, list) and flags, "catalog has no flags")
    require(len({flag.get("asset") for flag in flags if isinstance(flag, dict)}) == len(flags), "catalog has duplicate assets")
    for flag in flags:
        require(isinstance(flag, dict), "catalog flag is not an object")
        for key in ("name", "asset", "component", "kind"):
            require(isinstance(flag.get(key), str) and flag[key], f"catalog flag misses {key}")

    gallery = pages["index.html"][1]
    reference = pages["reference/index.html"][1]
    require(len(reference.rows) == len(flags), "reference row count differs from catalog")
    for flag in flags:
        asset = flag["asset"] + ".svg"
        component = flag["component"]
        require(asset in gallery.images, f"gallery misses {asset}")
        require(asset in reference.images, f"reference misses {asset}")
        require(component in reference.rows, f"reference misses row id {component}")
        require(f"reference/#{component}" in gallery.links, f"gallery misses link for {component}")
        code = flag["alpha2"] or flag["asset"]
        require(f"../playground/#{code}" in reference.links, f"reference misses playground link for {code}")


def check_llms(root: Path) -> None:
    file = root / "llms.txt"
    require(file.is_file(), "missing llms.txt")
    content = file.read_text(encoding="utf-8")
    require("Flagpack" in content and "Elixir" in content, "llms.txt has no project summary")
    for path in DOC_PATHS:
        require(page_url(path) in content, f"llms.txt misses {page_url(path)}")


def main() -> None:
    root = Path(sys.argv[1] if len(sys.argv) > 1 else "tmp/pages").resolve()
    require(root.is_dir(), f"missing output directory {root}")
    pages = parse_documents(root)
    check_page_metadata(pages)
    check_links(root, pages)
    check_sitemap(root)
    check_robots(root)
    check_catalog(root, pages)
    check_llms(root)
    print(f"Validated {len(pages)} pages, robots.txt, sitemap, catalog and llms.txt in {root}")


if __name__ == "__main__":
    main()
