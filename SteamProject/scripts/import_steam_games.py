#!/usr/bin/env python3
#
# API_BASE_URL=http://localhost:8000 
# python3 scripts/import_steam_games.py
"""Fetch Steam AppDetails and create missing catalog games through the Admin API."""

from __future__ import annotations

import argparse
import html
import json
import os
import re
import sys
import tempfile
import urllib.error
import urllib.parse
import urllib.request
from pathlib import Path
from typing import Any

from api_demo import ApiClient, ApiError


PROJECT_ROOT = Path(__file__).resolve().parents[1]
APP_LIST_PATH = PROJECT_ROOT / "storage" / "steam_app_ids.json"
IMAGE_DIRECTORY = PROJECT_ROOT / "public" / "assets" / "images" / "products"
STEAM_DETAILS_URL = "https://store.steampowered.com/api/appdetails"
USER_AGENT = "SteamProjectGameImporter/1.0"


def load_app_ids() -> list[int]:
    try:
        catalog = json.loads(APP_LIST_PATH.read_text(encoding="utf-8"))
    except OSError as error:
        raise ApiError(f"Cannot read Steam App ID list {APP_LIST_PATH}: {error}") from error
    except json.JSONDecodeError as error:
        raise ApiError(f"Steam App ID list is invalid JSON: {error}") from error

    if not isinstance(catalog, list) or not catalog:
        raise ApiError("Steam App ID list must be a non-empty JSON array.")

    app_ids: list[int] = []
    for game in catalog:
        app_id = game.get("app_id") if isinstance(game, dict) else None
        if isinstance(app_id, bool) or not isinstance(app_id, int) or app_id <= 0:
            raise ApiError("Each Steam game entry must have a positive integer app_id.")
        if app_id in app_ids:
            raise ApiError(f"Steam App ID {app_id} appears more than once in the list.")
        app_ids.append(app_id)
    return app_ids


def fetch_steam_data(app_id: int) -> dict[str, Any]:
    errors: list[str] = []
    for country, language in (("vn", "vietnamese"), ("us", "english")):
        query = urllib.parse.urlencode(
            {"appids": app_id, "cc": country, "l": language}
        )
        request = urllib.request.Request(
            f"{STEAM_DETAILS_URL}?{query}",
            headers={"Accept": "application/json", "User-Agent": USER_AGENT},
        )
        try:
            with urllib.request.urlopen(request, timeout=20) as response:
                body = response.read()
        except (urllib.error.HTTPError, urllib.error.URLError, TimeoutError) as error:
            errors.append(f"{country}: {error}")
            continue

        try:
            result = json.loads(body.decode("utf-8"))
        except (UnicodeDecodeError, json.JSONDecodeError) as error:
            errors.append(f"{country}: invalid JSON ({error})")
            continue

        entry = result.get(str(app_id)) if isinstance(result, dict) else None
        data = entry.get("data") if isinstance(entry, dict) and entry.get("success") else None
        if isinstance(data, dict) and str(data.get("name", "")).strip():
            return data
        errors.append(f"{country}: Steam returned no app details")

    raise ApiError(f"Could not fetch Steam App ID {app_id}: {'; '.join(errors)}")


def minor_units_to_vnd(amount: Any) -> int:
    try:
        value = int(amount)
    except (TypeError, ValueError) as error:
        raise ApiError("Steam returned an invalid price amount.") from error
    if value < 0:
        raise ApiError("Steam returned a negative price amount.")
    return (value + 50) // 100


def build_api_payload(app_id: int, data: dict[str, Any]) -> dict[str, Any]:
    name = str(data.get("name", "")).strip()
    if not name:
        raise ApiError(f"Steam App ID {app_id} has no game name.")

    if bool(data.get("is_free")):
        base_price = 0
        final_price = 0
    else:
        price = data.get("price_overview")
        if not isinstance(price, dict):
            raise ApiError(
                f"Steam App ID {app_id} has no Vietnam price; refusing to import it as free."
            )
        base_price = minor_units_to_vnd(price.get("initial"))
        final_price = minor_units_to_vnd(price.get("final"))
        if final_price > base_price:
            raise ApiError(f"Steam returned an invalid price range for App ID {app_id}.")

    discount = (
        round((base_price - final_price) * 100 / base_price, 2)
        if base_price > 0
        else 0
    )
    description = html.unescape(
        re.sub(r"<[^>]*>", "", str(data.get("short_description", "")))
    )
    description = " ".join(description.split())

    tags: list[str] = []
    genres = data.get("genres", [])
    if isinstance(genres, list):
        for genre in genres:
            tag = str(genre.get("description", "")).strip() if isinstance(genre, dict) else ""
            if tag and tag not in tags:
                tags.append(tag)

    return {
        "action": "create",
        "steam_app_id": app_id,
        "name": name,
        "summary": description,
        "description": description,
        "base_price": base_price,
        "discount_check": discount,
        "tags": tags,
        "image": f"steam_{app_id}.jpg",
    }


def download_header_image(data: dict[str, Any], app_id: int) -> bytes:
    image_url = str(data.get("header_image", "")).strip()
    parsed_url = urllib.parse.urlparse(image_url)
    hostname = (parsed_url.hostname or "").lower()
    if (
        parsed_url.scheme != "https"
        or not (hostname == "steamstatic.com" or hostname.endswith(".steamstatic.com"))
    ):
        raise ApiError(f"Steam App ID {app_id} has an invalid header image URL.")

    request = urllib.request.Request(image_url, headers={"User-Agent": USER_AGENT})
    try:
        with urllib.request.urlopen(request, timeout=30) as response:
            content_type = response.headers.get_content_type()
            image = response.read()
    except (urllib.error.HTTPError, urllib.error.URLError, TimeoutError) as error:
        raise ApiError(f"Could not download header image for App ID {app_id}: {error}") from error

    if not content_type.startswith("image/") or not image:
        raise ApiError(f"Steam returned an invalid header image for App ID {app_id}.")
    return image


def cache_header_image(app_id: int, image: bytes) -> tuple[Path, bool]:
    IMAGE_DIRECTORY.mkdir(parents=True, exist_ok=True)
    target = IMAGE_DIRECTORY / f"steam_{app_id}.jpg"
    if target.exists():
        return target, False

    file_descriptor, temporary_path = tempfile.mkstemp(
        prefix=f".steam_{app_id}.",
        suffix=".tmp",
        dir=IMAGE_DIRECTORY,
    )
    try:
        with os.fdopen(file_descriptor, "wb") as image_file:
            image_file.write(image)
        os.replace(temporary_path, target)
    except OSError:
        try:
            os.unlink(temporary_path)
        except FileNotFoundError:
            pass
        raise
    return target, True


def import_games(app_ids: list[int]) -> None:
    client = ApiClient()
    user = client.ensure_authenticated(required_role="admin")
    response = client.json_request("/api/admin/products")
    products = response.get("products")
    if not isinstance(products, list):
        raise ApiError("Admin product API returned an invalid product list.")

    existing_app_ids = {
        str(product.get("steam_app_id"))
        for product in products
        if isinstance(product, dict) and product.get("steam_app_id") is not None
    }
    print(f"Importing as Admin {user.get('username')}.")

    imported = 0
    skipped = 0
    for app_id in app_ids:
        if str(app_id) in existing_app_ids:
            print(f"Skip {app_id}: already linked to a catalog game.")
            skipped += 1
            continue

        data = fetch_steam_data(app_id)
        payload = build_api_payload(app_id, data)
        image = download_header_image(data, app_id)
        image_path, image_created = cache_header_image(app_id, image)
        try:
            result = client.json_request(
                "/api/admin/products",
                method="POST",
                payload=payload,
            )
        except (ApiError, OSError):
            if image_created:
                image_path.unlink(missing_ok=True)
            raise

        saved = result.get("products")
        if not isinstance(saved, list) or not any(
            isinstance(product, dict)
            and str(product.get("steam_app_id")) == str(app_id)
            for product in saved
        ):
            raise ApiError(
                f"API reported success but App ID {app_id} was not present afterward."
            )
        existing_app_ids.add(str(app_id))
        imported += 1
        print(f"Imported {app_id}: {payload['name']}")

    print(f"Done. Imported {imported}; skipped existing {skipped}.")


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--app-id",
        type=int,
        action="append",
        help="Steam App ID to import. Repeat to select multiple games; defaults to the shared list.",
    )
    parser.add_argument(
        "--dry-run",
        action="store_true",
        help="Fetch and print Steam metadata without logging in or changing the catalog.",
    )
    return parser


def main() -> int:
    args = build_parser().parse_args()
    app_ids = args.app_id if args.app_id is not None else load_app_ids()
    if not app_ids or any(app_id <= 0 for app_id in app_ids):
        print("Steam App IDs must be positive integers.", file=sys.stderr)
        return 2
    if len(set(app_ids)) != len(app_ids):
        print("Steam App IDs must not contain duplicates.", file=sys.stderr)
        return 2

    try:
        if args.dry_run:
            for app_id in app_ids:
                payload = build_api_payload(app_id, fetch_steam_data(app_id))
                print(json.dumps(payload, ensure_ascii=False))
            return 0
        import_games(app_ids)
    except (ApiError, OSError) as error:
        print(f"Steam import failed: {error}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
