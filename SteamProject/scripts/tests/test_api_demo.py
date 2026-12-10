import argparse
import contextlib
import io
import json
import sys
import unittest
from pathlib import Path
from unittest.mock import Mock

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from api_demo import ApiError, build_parser, parse_cart_item, resolve_cart_items, run_product


class CartInputTests(unittest.TestCase):
    def test_parser_accepts_repeated_cart_items(self):
        args = build_parser().parse_args(
            ["cart", "--item", "10:2", "--item", "11:3"]
        )

        self.assertEqual(args.item, [(10, 2), (11, 3)])

    def test_parse_cart_item_accepts_positive_game_and_quantity(self):
        self.assertEqual(parse_cart_item("10:2"), (10, 2))
        self.assertEqual(parse_cart_item("3:99"), (3, 99))

    def test_parse_cart_item_rejects_malformed_or_out_of_range_values(self):
        for value in ("10", "x:2", "0:1", "1:0", "1:100"):
            with self.subTest(value=value), self.assertRaises(argparse.ArgumentTypeError):
                parse_cart_item(value)

    def test_resolve_cart_items_merges_duplicate_games(self):
        args = argparse.Namespace(
            item=[(10, 2), (11, 3), (10, 4)],
            game_id=None,
            quantity=None,
        )

        self.assertEqual(
            resolve_cart_items(Mock(), args),
            [{"id": 10, "qty": 6}, {"id": 11, "qty": 3}],
        )

    def test_resolve_cart_items_rejects_aggregate_over_server_limit(self):
        args = argparse.Namespace(
            item=[(10, 60), (10, 40)],
            game_id=None,
            quantity=None,
        )

        with self.assertRaisesRegex(ApiError, "cannot exceed 99"):
            resolve_cart_items(Mock(), args)

    def test_resolve_cart_items_keeps_legacy_single_item_arguments(self):
        args = argparse.Namespace(item=[], game_id=10, quantity=2)

        self.assertEqual(resolve_cart_items(Mock(), args), [{"id": 10, "qty": 2}])


class MultipleProductSearchTests(unittest.TestCase):
    def test_parser_accepts_repeated_search_queries(self):
        args = build_parser().parse_args(
            ["product", "--search", "first title", "--search", "second"]
        )

        self.assertEqual(args.search, ["first title", "second"])

    def test_run_product_calls_api_for_each_search_query(self):
        client = Mock()
        client.ensure_authenticated.return_value = {"username": "demo"}
        client.json_request.side_effect = [
            {"products": [{"name": "First"}], "actor": None},
            {"products": [{"name": "Second"}], "actor": None},
        ]
        output = io.StringIO()

        with contextlib.redirect_stdout(output):
            run_product(client, argparse.Namespace(search=["first title", "second"]))

        self.assertEqual(
            [call.args[0] for call in client.json_request.call_args_list],
            [
                "/api/products?q=first+title",
                "/api/products?q=second",
            ],
        )
        json_start = output.getvalue().find("{\n")
        response = json.loads(output.getvalue()[json_start:])
        self.assertEqual(
            [result["query"] for result in response["searches"]],
            ["first title", "second"],
        )


if __name__ == "__main__":
    unittest.main()
