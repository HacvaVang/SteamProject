#!/usr/bin/env python3
"""Call the live SteamProject APIs with a persistent, per-user PHP session cookie."""

from __future__ import annotations

import argparse
import getpass
import hashlib
import http.cookiejar
import json
import os
import sys
import urllib.error
import urllib.parse
import urllib.request
from pathlib import Path
from typing import Any


class ApiError(RuntimeError):
    pass


class ApiClient:
    def __init__(self) -> None:
        self.base_url = os.environ.get("API_BASE_URL", "http://127.0.0.1:8000").rstrip("/")
        parsed_url = urllib.parse.urlparse(self.base_url)
        if parsed_url.scheme not in {"http", "https"} or not parsed_url.netloc:
            raise ApiError("API_BASE_URL must be an absolute http:// or https:// URL.")
        if parsed_url.scheme == "http" and parsed_url.hostname not in {
            "localhost",
            "127.0.0.1",
            "::1",
        }:
            raise ApiError("Refusing to send credentials or session cookies over non-local HTTP.")

        self.username = os.environ.get("DEMO_USERNAME", "").strip()
        if not self.username:
            self.username = input("Account username/email: ").strip()
        if not self.username:
            raise ApiError("A demo account username is required.")

        cookie_path = os.environ.get("DEMO_COOKIE_FILE")
        if cookie_path:
            self.cookie_path = Path(cookie_path).expanduser()
        else:
            account_key = hashlib.sha256(self.username.casefold().encode("utf-8")).hexdigest()[:16]
            self.cookie_path = Path.home() / ".cache" / "steamproject" / f"session-{account_key}.lwp"
            self.cookie_path.parent.mkdir(mode=0o700, parents=True, exist_ok=True)
            os.chmod(self.cookie_path.parent, 0o700)
        self.cookie_path.parent.mkdir(parents=True, exist_ok=True)

        self.cookies = http.cookiejar.LWPCookieJar(str(self.cookie_path))
        if self.cookie_path.is_file():
            try:
                self.cookies.load(ignore_discard=True, ignore_expires=True)
            except http.cookiejar.LoadError as error:
                raise ApiError(f"Cannot read cookie jar {self.cookie_path}: {error}") from error
        self.opener = urllib.request.build_opener(
            urllib.request.HTTPCookieProcessor(self.cookies)
        )
        self.csrf_token = ""

    def matches_account(self, user: Any) -> bool:
        if not isinstance(user, dict):
            return False
        account_names = {
            str(user.get("username", "")).casefold(),
            str(user.get("email", "")).casefold(),
        }
        return self.username.casefold() in account_names

    def request(
        self,
        path: str,
        method: str = "GET",
        payload: dict[str, Any] | None = None,
        form: dict[str, str] | None = None,
    ) -> tuple[int, bytes]:
        headers = {"Accept": "application/json"}
        body = None
        if payload is not None:
            body = json.dumps(payload).encode("utf-8")
            headers["Content-Type"] = "application/json"
        elif form is not None:
            body = urllib.parse.urlencode(form).encode("utf-8")
            headers["Content-Type"] = "application/x-www-form-urlencoded"
        if self.csrf_token and method.upper() not in {"GET", "HEAD"}:
            headers["X-CSRF-Token"] = self.csrf_token

        request = urllib.request.Request(
            f"{self.base_url}/{path.lstrip('/')}",
            data=body,
            headers=headers,
            method=method.upper(),
        )
        try:
            with self.opener.open(request, timeout=20) as response:
                status, content = response.status, response.read()
        except urllib.error.HTTPError as error:
            status, content = error.code, error.read()
        except urllib.error.URLError as error:
            raise ApiError(f"API request failed: {error.reason}") from error

        self.save_cookies()
        return status, content

    def json_request(
        self,
        path: str,
        method: str = "GET",
        payload: dict[str, Any] | None = None,
    ) -> dict[str, Any]:
        status, content = self.request(path, method, payload=payload)
        if status == 401 and path != "/api/session":
            session = self.session_status()
            if (
                session.get("authenticated") is not True
                or not self.matches_account(session.get("user"))
            ):
                self.login()
            status, content = self.request(path, method, payload=payload)
        try:
            result = json.loads(content)
        except (json.JSONDecodeError, UnicodeDecodeError) as error:
            raise ApiError(f"{method} {path} returned a non-JSON response (HTTP {status}).") from error
        if not isinstance(result, dict):
            raise ApiError(f"{method} {path} returned an unexpected response.")
        if status >= 400 or not result.get("ok", False):
            raise ApiError(str(result.get("message", f"HTTP {status}")))
        return result

    def session_status(self) -> dict[str, Any]:
        result = self.json_request("/api/session")
        self.csrf_token = str(result.get("csrf", ""))
        return result

    def ensure_authenticated(self, required_role: str | None = None) -> dict[str, Any]:
        status = self.session_status()
        user = status.get("user")
        valid_user = status.get("authenticated") is True and self.matches_account(user)
        if not valid_user:
            self.login()
            status = self.session_status()
            user = status.get("user")
            valid_user = status.get("authenticated") is True and self.matches_account(user)
        if not valid_user or not isinstance(user, dict):
            raise ApiError("Login failed. Check DEMO_USERNAME and DEMO_PASSWORD.")
        if required_role == "admin" and user.get("role") != "admin":
            raise ApiError("This API requires an admin account; the current account has no admin role.")
        return user

    def login(self) -> None:
        password = os.environ.get("DEMO_PASSWORD")
        if password is None:
            password = getpass.getpass("Account password (only needed when the saved session expires): ")
        if not password:
            raise ApiError("A password is required to create or renew the saved session.")

        if not self.csrf_token:
            self.session_status()
        status_code, content = self.request(
            "/api/auth/login",
            method="POST",
            payload={
                "username": self.username,
                "password": password,
                "csrf": self.csrf_token,
            },
        )
        try:
            login_result = json.loads(content)
        except (json.JSONDecodeError, UnicodeDecodeError) as error:
            raise ApiError(f"POST /api/auth/login returned a non-JSON response (HTTP {status_code}).") from error
        if status_code >= 400 or not isinstance(login_result, dict) or not login_result.get("ok"):
            message = login_result.get("message", f"HTTP {status_code}") if isinstance(login_result, dict) else f"HTTP {status_code}"
            raise ApiError(str(message))
        status = self.session_status()
        user = status.get("user")
        if (
            status.get("authenticated") is not True
            or not self.matches_account(user)
        ):
            raise ApiError("Login failed. Check the account username and password.")
        print(f"Signed in as {user.get('username')} (role: {user.get('role')}).")

    def save_cookies(self) -> None:
        descriptor = os.open(self.cookie_path, os.O_CREAT | os.O_WRONLY, 0o600)
        os.close(descriptor)
        os.chmod(self.cookie_path, 0o600)
        self.cookies.save(ignore_discard=True, ignore_expires=True)
        os.chmod(self.cookie_path, 0o600)


def product_list(client: ApiClient, search: str) -> list[dict[str, Any]]:
    path = "/api/products"
    if search:
        path += "?" + urllib.parse.urlencode({"q": search})
    result = client.json_request(path)
    products = result.get("products")
    if not isinstance(products, list):
        raise ApiError("Product API returned an invalid product list.")
    actor = result.get("actor")
    print(f"Actor: {actor or 'guest'}")
    return products


def run_product(client: ApiClient, args: argparse.Namespace) -> None:
    user = client.ensure_authenticated()
    queries = args.search or [""]
    search_results = []
    for query in queries:
        products = product_list(client, query)
        search_results.append({"query": query, "count": len(products), "products": products})

    if len(search_results) == 1:
        result = search_results[0]
        output = {"user": user, "count": result["count"], "products": result["products"]}
    else:
        output = {"user": user, "searches": search_results}
    print(json.dumps(output, ensure_ascii=False, indent=2))


def get_game_id(client: ApiClient, requested_id: int | None) -> int:
    if requested_id is not None:
        return requested_id
    products = product_list(client, "")
    if not products:
        raise ApiError("No products exist. Seed the game catalog before running cart/order demos.")
    try:
        return int(products[0]["game_id"])
    except (KeyError, TypeError, ValueError) as error:
        raise ApiError("The first product does not have a valid game_id.") from error


def resolve_cart_items(client: ApiClient, args: argparse.Namespace) -> list[dict[str, int]]:
    requested_items = args.item or []
    if requested_items:
        if args.game_id is not None or args.quantity is not None:
            raise ApiError("Use repeated --item values or --game-id/--quantity, not both.")

        quantities: dict[int, int] = {}
        for game_id, quantity in requested_items:
            quantities[game_id] = quantities.get(game_id, 0) + quantity
            if quantities[game_id] > 99:
                raise ApiError(f"Combined quantity for game {game_id} cannot exceed 99.")
        return [{"id": game_id, "qty": quantity} for game_id, quantity in quantities.items()]

    game_id = get_game_id(client, args.game_id)
    return [{"id": game_id, "qty": args.quantity or 1}]


def parse_cart_item(value: str) -> tuple[int, int]:
    parts = value.split(":")
    if len(parts) != 2:
        raise argparse.ArgumentTypeError("Use GAME_ID:QUANTITY, for example 10:2.")
    try:
        game_id, quantity = (int(part) for part in parts)
    except ValueError as error:
        raise argparse.ArgumentTypeError("Game ID and quantity must be integers.") from error
    if game_id < 1:
        raise argparse.ArgumentTypeError("Game ID must be a positive integer.")
    if not 1 <= quantity <= 99:
        raise argparse.ArgumentTypeError("Quantity must be between 1 and 99.")
    return game_id, quantity


def run_cart(client: ApiClient, args: argparse.Namespace) -> None:
    user = client.ensure_authenticated()
    result = client.json_request(
        "/cart/sync",
        method="POST",
        payload={"items": resolve_cart_items(client, args)},
    )
    print(json.dumps({"user": user, "cart": result.get("cart")}, ensure_ascii=False, indent=2))


def run_order(client: ApiClient, args: argparse.Namespace) -> None:
    user = client.ensure_authenticated()
    cart = client.json_request(
        "/cart/sync",
        method="POST",
        payload={"items": resolve_cart_items(client, args)},
    )
    order = client.json_request("/cart/checkout", method="POST", payload={})
    print(
        json.dumps(
            {"user": user, "cart_id": cart.get("cart", {}).get("cart_id"), "order": order},
            ensure_ascii=False,
            indent=2,
        )
    )


def run_admin_product(client: ApiClient, args: argparse.Namespace) -> None:
    user = client.ensure_authenticated(required_role="admin")
    current = client.json_request("/api/admin/products").get("products", [])
    existing = next(
        (item for item in current if str(item.get("name", "")).casefold() == args.name.casefold()),
        None,
    )
    if existing is None:
        result = client.json_request(
            "/api/admin/products",
            method="POST",
            payload={
                "action": "create",
                "name": args.name,
                "summary": "Created/updated by the authenticated API demo script.",
                "description": "A real MySQL-backed API demo product.",
                "base_price": args.price,
                "discount_check": 0,
                "tags": ["API demo"],
            },
        )
        action = "created"
    else:
        result = client.json_request(
            "/api/admin/products",
            method="POST",
            payload={
                "action": "update",
                "id": existing.get("game_id"),
                "name": args.name,
                "summary": "Updated by the authenticated API demo script.",
                "description": "A real MySQL-backed API demo product.",
                "base_price": args.price,
                "discount_check": 0,
                "tags": ["API demo"],
            },
        )
        action = "updated"
    changed = next(
        (item for item in result.get("products", []) if str(item.get("name", "")).casefold() == args.name.casefold()),
        None,
    )
    if changed is None:
        raise ApiError("Admin product API returned success but the product was not present after saving.")
    print(json.dumps({"user": user, "action": action, "product": changed}, ensure_ascii=False, indent=2))


def run_admin_order(client: ApiClient, args: argparse.Namespace) -> None:
    user = client.ensure_authenticated(required_role="admin")
    result = client.json_request("/api/admin/commerce?resource=orders")
    orders = result.get("orders")
    if not isinstance(orders, list) or not orders:
        raise ApiError("No orders exist. Run the order demo as a regular account first.")

    if args.order_id is None:
        order = orders[0]
    else:
        order = next((item for item in orders if int(item.get("order_id", 0)) == args.order_id), None)
    if order is None:
        raise ApiError("The requested order was not found.")

    transitions = {
        "pending": "processing",
        "processing": "completed",
        "completed": "processing",
        "cancelled": "processing",
    }
    new_status = args.status or transitions.get(str(order.get("status", "")), "processing")
    if new_status == order.get("status"):
        raise ApiError("The order already has that status; choose a different --status to make a database change.")

    changed = client.json_request(
        "/api/admin/commerce",
        method="POST",
        payload={"type": "order", "action": "update", "id": order["order_id"], "status": new_status},
    )
    verified = client.json_request("/api/admin/commerce?resource=orders").get("orders", [])
    updated = next(
        (item for item in verified if int(item.get("order_id", 0)) == int(order["order_id"])),
        None,
    )
    if updated is None or updated.get("status") != new_status:
        raise ApiError("Admin order API did not return the saved order status.")
    visible_order = {
        key: updated.get(key)
        for key in ("order_id", "customer_name", "status", "total_price", "item_count", "created_at", "items")
    }
    print(
        json.dumps(
            {"user": user, "result": changed, "order": visible_order},
            ensure_ascii=False,
            indent=2,
        )
    )


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(description=__doc__)
    subparsers = parser.add_subparsers(dest="command", required=True)

    product = subparsers.add_parser("product", help="List/search products through GET /api/products.")
    product.add_argument(
        "--search",
        action="append",
        default=[],
        help="Optional product search query; repeat the flag to test multiple queries.",
    )

    for command, help_text in [
        ("cart", "Sync an authenticated user's cart to MySQL."),
        ("order", "Create an order from an authenticated user's cart."),
    ]:
        subparser = subparsers.add_parser(command, help=help_text)
        subparser.add_argument("--game-id", type=int, help="Product ID; defaults to the first catalog item.")
        subparser.add_argument("--quantity", type=int, choices=range(1, 100))
        subparser.add_argument(
            "--item",
            action="append",
            type=parse_cart_item,
            metavar="GAME_ID:QUANTITY",
            help="Add an item to the cart; repeat for multiple products (example: --item 10:2).",
        )

    admin_product = subparsers.add_parser("admin-product", help="Create/update a product through the Admin API.")
    admin_product.add_argument("--name", default="API Demo Product")
    admin_product.add_argument("--price", type=int, default=12345)

    admin_order = subparsers.add_parser("admin-order", help="Change and verify an order's status.")
    admin_order.add_argument("--order-id", type=int, help="Defaults to the newest order.")
    admin_order.add_argument(
        "--status",
        choices=["pending", "processing", "completed", "cancelled"],
        help="Defaults to the next demo status for the selected order.",
    )
    return parser


def main() -> int:
    parser = build_parser()
    parser.add_argument(
        "--reauth",
        action="store_true",
        help="Discard this account's saved cookie before logging in.",
    )
    args = parser.parse_args()
    handlers = {
        "product": run_product,
        "cart": run_cart,
        "order": run_order,
        "admin-product": run_admin_product,
        "admin-order": run_admin_order,
    }
    try:
        client = ApiClient()
        if args.reauth:
            client.cookies.clear()
            client.save_cookies()
        handlers[args.command](client, args)
    except (ApiError, OSError) as error:
        print(f"API demo failed: {error}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
