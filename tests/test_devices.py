import importlib.util
import json
import pathlib
import tempfile
import unittest

spec = importlib.util.spec_from_file_location("devices", pathlib.Path(__file__).parents[1] / "qml" / "devices.py")
devices = importlib.util.module_from_spec(spec)
spec.loader.exec_module(devices)


class Readings(unittest.TestCase):
    def test_mouse(self):
        parse = lambda h: devices.parse_mouse(bytes.fromhex(h))
        self.assertEqual(parse("035540014e"), (0x55, 78, False, False))
        self.assertEqual(parse("0355400345"), (0x55, 69, True, False))
        self.assertEqual(parse("0355400264"), (0x55, 100, False, True))
        for other in ("025540014e", "035510014e", "03554001ff", "03554001", ""):
            self.assertIsNone(parse(other))

    def test_headset(self):
        def text(status, level):
            return json.dumps({"devices": [{"product": "P", "id_vendor": "0x291d", "id_product": "0x385d",
                "capabilities": ["CAP_BATTERY_STATUS"], "battery": {"status": status, "level": level}}]})
        self.assertEqual(devices.parse_headsets(text("BATTERY_AVAILABLE", 50)), [("291d:385d", "P", 50, False)])
        self.assertEqual(devices.parse_headsets(text("BATTERY_CHARGING", 50)), [("291d:385d", "P", 50, True)])
        self.assertEqual(devices.parse_headsets(text("BATTERY_UNAVAILABLE", -1)), [("291d:385d", "P", None, False)])
        self.assertEqual(devices.parse_headsets('{"devices": []}'), [])

    def test_last_level_survives_a_restart(self):
        with tempfile.TemporaryDirectory() as d:
            devices.STATE, devices.HISTORY = d, d + "/h.tsv"
            devices.Board().put("k", "n", "mouse", 42)
            board = devices.Board()
            board.put("k", "n", "mouse", None)
            self.assertEqual((board.devices["k"]["percent"], board.devices["k"]["asleep"]), (42, True))


if __name__ == "__main__":
    unittest.main()
