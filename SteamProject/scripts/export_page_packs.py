#!/usr/bin/env python3
"""Export rendered GET pages and their local frontend assets into standalone folders."""

from __future__ import annotations

import argparse
from html.parser import HTMLParser
import os
from pathlib import Path, PurePosixPath
import re
import subprocess
import sys
import tempfile
import time
from urllib.error import HTTPError, URLError
from urllib.parse import urljoin, urlparse
from urllib.request import urlopen


PROJECT_ROOT = Path(__file__).resolve().parents[1]
PAGES = [
    ("trang-chu", "/", "Trang chủ"),
    ("san-pham", "/products", "Sản phẩm"),
    ("chi-tiet-san-pham", "/product?id=1", "Chi tiết sản phẩm (id=1)"),
    ("gio-hang", "/cart", "Giỏ hàng"),
    ("ve-chung-toi", "/about", "Về chúng tôi"),
    ("tin-tuc", "/news", "Tin tức"),
    ("chi-tiet-tin-tuc", "/news/detail?id=1", "Chi tiết tin tức (id=1)"),
    ("faq", "/faq", "FAQ"),
    ("chi-tiet-faq", "/faq/detail?id=1", "Chi tiết FAQ (id=1)"),
    ("hoi-dap", "/qa", "Hỏi đáp"),
    ("chi-tiet-hoi-dap", "/qa/detail?id=1", "Chi tiết hỏi đáp (id=1)"),
    ("lien-he", "/contact", "Liên hệ"),
    ("dang-nhap", "/login", "Đăng nhập"),
    ("dang-ky", "/register", "Đăng ký"),
    ("admin-san-pham", "/admin/products", "Admin - Sản phẩm"),
    ("admin-don-hang", "/admin/orders", "Admin - Đơn hàng"),
    ("admin-tin-tuc", "/admin/news", "Admin - Tin tức"),
    ("admin-hoi-dap", "/admin/qa", "Admin - Hỏi đáp"),
    ("admin-chi-tiet-hoi-dap", "/admin/qa/detail?id=1", "Admin - Chi tiết hỏi đáp (id=1)"),
    ("admin-faq", "/admin/faqs", "Admin - FAQ"),
    ("admin-cai-dat", "/admin/settings", "Admin - Cài đặt"),
    ("admin-lien-he", "/admin/contacts", "Admin - Liên hệ"),
    ("admin-chi-tiet-lien-he", "/admin/contacts/detail?id=1", "Admin - Chi tiết liên hệ (id=1)"),
]

CSS_URL = re.compile(
    r"""url\(\s*(?P<quote>['"]?)(?P<url>[^'")]+)(?P=quote)\s*\)""",
    re.IGNORECASE,
)
CSS_IMPORT = re.compile(r"""@import\s+(?P<quote>['"])(?P<url>[^'"]+)(?P=quote)""", re.IGNORECASE)


class AssetParser(HTMLParser):
    def __init__(self) -> None:
        super().__init__(convert_charrefs=False)
        self.urls: list[str] = []

    def handle_starttag(self, tag: str, attrs: list[tuple[str, str | None]]) -> None:
        values = dict(attrs)
        if tag == "link" and "stylesheet" in (values.get("rel") or "").lower().split():
            self._add(values.get("href"))
        if tag == "script":
            self._add(values.get("src"))
        for attribute in ("src", "poster"):
            self._add(values.get(attribute))
        style = values.get("style")
        if style:
            self.urls.extend(match.group("url").strip() for match in CSS_URL.finditer(style))

    def handle_startendtag(self, tag: str, attrs: list[tuple[str, str | None]]) -> None:
        self.handle_starttag(tag, attrs)

    def _add(self, value: str | None) -> None:
        if value:
            self.urls.append(value.strip())


def local_asset_path(url: str, base_url: str) -> Path | None:
    absolute = urljoin(base_url, url)
    parsed = urlparse(absolute)
    if parsed.netloc != urlparse(base_url).netloc:
        return None

    path = parsed.path
    for prefix in ("/public/", "/"):
        if path.startswith(prefix):
            relative = path[len(prefix) :]
            parts = PurePosixPath(relative).parts
            if parts and parts[0] in {"assets", "uploads"} and all(
                part not in {"", ".", ".."} for part in parts
            ):
                return Path(*parts)
    return None


class PageExporter:
    def __init__(self, base_url: str, output_dir: Path) -> None:
        self.base_url = base_url.rstrip("/")
        self.output_dir = output_dir
        self.failures: list[str] = []

    def request(self, url: str) -> tuple[bytes, int]:
        try:
            with urlopen(url, timeout=20) as response:
                return response.read(), response.status
        except HTTPError as error:
            return error.read(), error.code

    def fetch_asset(self, asset_url: str, page_dir: Path, page_url: str) -> str | None:
        output_path = local_asset_path(asset_url, page_url)
        if output_path is None:
            return None

        absolute_url = urljoin(page_url, asset_url)
        target = page_dir / output_path
        try:
            content, status = self.request(absolute_url)
            if status >= 400:
                raise OSError(f"HTTP {status}")
        except (OSError, URLError, TimeoutError) as error:
            self.failures.append(f"{absolute_url}: {error}")
            return None

        target.parent.mkdir(parents=True, exist_ok=True)
        if output_path.suffix.lower() == ".css":
            css = content.decode("utf-8", errors="replace")
            css = self.rewrite_css(css, absolute_url, page_dir, target)
            target.write_text(css, encoding="utf-8")
        else:
            target.write_bytes(content)
        return output_path.as_posix()

    def rewrite_css(self, css: str, css_url: str, page_dir: Path, css_path: Path) -> str:
        def rewrite(match: re.Match[str]) -> str:
            asset_url = match.group("url").strip()
            local_path = local_asset_path(asset_url, css_url)
            if local_path is None:
                return match.group(0)
            saved_path = self.fetch_asset(asset_url, page_dir, css_url)
            if saved_path is None:
                return match.group(0)
            relative = os.path.relpath(page_dir / saved_path, css_path.parent)
            return f"url({match.group('quote')}{relative}{match.group('quote')})"

        css = CSS_URL.sub(rewrite, css)

        def rewrite_import(match: re.Match[str]) -> str:
            asset_url = match.group("url")
            local_path = local_asset_path(asset_url, css_url)
            if local_path is None:
                return match.group(0)
            saved_path = self.fetch_asset(asset_url, page_dir, css_url)
            if saved_path is None:
                return match.group(0)
            relative = os.path.relpath(page_dir / saved_path, css_path.parent)
            return f"@import {match.group('quote')}{relative}{match.group('quote')}"

        return CSS_IMPORT.sub(rewrite_import, css)

    def export_page(self, slug: str, route: str, title: str) -> None:
        page_url = f"{self.base_url}{route}"
        page_dir = self.output_dir / slug
        page_dir.mkdir(parents=True, exist_ok=True)
        try:
            content, status = self.request(page_url)
        except (OSError, URLError, TimeoutError) as error:
            self.failures.append(f"{page_url}: {error}")
            return

        html = content.decode("utf-8", errors="replace")
        parser = AssetParser()
        parser.feed(html)
        replacements: dict[str, str] = {}
        for asset_url in dict.fromkeys(parser.urls):
            saved_path = self.fetch_asset(asset_url, page_dir, page_url)
            if saved_path is not None:
                replacements[asset_url] = saved_path

        for original, relative in replacements.items():
            html = html.replace(f'"{original}"', f'"{relative}"')
            html = html.replace(f"'{original}'", f"'{relative}'")

        (page_dir / "index.html").write_text(html, encoding="utf-8")
        print(f"[{status}] {title}: {page_dir / 'index.html'}")


def wait_for_server(base_url: str, process: subprocess.Popen[bytes]) -> None:
    deadline = time.monotonic() + 15
    while time.monotonic() < deadline:
        if process.poll() is not None:
            raise RuntimeError("PHP server đã thoát trước khi sẵn sàng.")
        try:
            with urlopen(base_url, timeout=1):
                return
        except (OSError, URLError, TimeoutError):
            time.sleep(0.25)
    raise RuntimeError(f"Không thể kết nối PHP server tại {base_url}")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--output",
        type=Path,
        default=PROJECT_ROOT / "exports" / "page-packs",
        help="Thư mục xuất (mặc định: SteamProject/exports/page-packs)",
    )
    parser.add_argument(
        "--base-url",
        help="Dùng site đang chạy sẵn thay vì tự bật PHP server, ví dụ http://localhost:8000",
    )
    parser.add_argument("--port", type=int, default=8765, help="Cổng PHP server tự bật (mặc định: 8765)")
    args = parser.parse_args()

    server: subprocess.Popen[bytes] | None = None
    log_file = tempfile.TemporaryFile()
    base_url = args.base_url.rstrip("/") if args.base_url else f"http://127.0.0.1:{args.port}"
    try:
        if not args.base_url:
            server = subprocess.Popen(
                ["php", "-S", f"127.0.0.1:{args.port}", "-t", ".", "public/index.php"],
                cwd=PROJECT_ROOT,
                stdout=log_file,
                stderr=subprocess.STDOUT,
            )
            wait_for_server(base_url, server)

        exporter = PageExporter(base_url, args.output.resolve())
        args.output.mkdir(parents=True, exist_ok=True)
        for slug, route, title in PAGES:
            exporter.export_page(slug, route, title)

        if exporter.failures:
            print("\nMột số tài nguyên không tải được:", file=sys.stderr)
            for failure in exporter.failures:
                print(f"- {failure}", file=sys.stderr)
        print(f"\nĐã xuất {len(PAGES)} trang vào: {args.output.resolve()}")
        return 1 if exporter.failures else 0
    except (OSError, RuntimeError) as error:
        print(f"Lỗi xuất trang: {error}", file=sys.stderr)
        if server is not None and server.poll() is not None:
            log_file.seek(0)
            logs = log_file.read().decode("utf-8", errors="replace")
            if logs:
                print(logs, file=sys.stderr)
        return 1
    finally:
        if server is not None and server.poll() is None:
            server.terminate()
            try:
                server.wait(timeout=5)
            except subprocess.TimeoutExpired:
                server.kill()
                server.wait()
        log_file.close()


if __name__ == "__main__":
    raise SystemExit(main())
