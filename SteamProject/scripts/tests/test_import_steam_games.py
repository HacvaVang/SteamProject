import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import import_steam_games
from api_demo import ApiError


class BuildApiPayloadTests(unittest.TestCase):
    def test_builds_paid_game_payload_from_steam_prices_and_genres(self):
        payload = import_steam_games.build_api_payload(
            1086940,
            {
                "name": "Baldur's Gate 3",
                "short_description": "<b>Adventure</b> &amp; role-playing game",
                "price_overview": {"initial": 60000000, "final": 45000000},
                "genres": [{"description": "RPG"}, {"description": "RPG"}],
            },
        )

        self.assertEqual(payload["steam_app_id"], 1086940)
        self.assertEqual(payload["base_price"], 600000)
        self.assertEqual(payload["discount_check"], 25)
        self.assertEqual(payload["summary"], "Adventure & role-playing game")
        self.assertEqual(payload["tags"], ["RPG"])
        self.assertEqual(payload["image"], "steam_1086940.jpg")

    def test_free_game_has_zero_price(self):
        payload = import_steam_games.build_api_payload(
            570,
            {"name": "Free Game", "is_free": True},
        )

        self.assertEqual(payload["base_price"], 0)
        self.assertEqual(payload["discount_check"], 0)

    def test_paid_game_without_region_price_is_rejected(self):
        with self.assertRaisesRegex(ApiError, "refusing to import it as free"):
            import_steam_games.build_api_payload(1086940, {"name": "Unavailable game"})


if __name__ == "__main__":
    unittest.main()
