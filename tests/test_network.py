import importlib.util
import pathlib
import tempfile
import unittest
from unittest import mock

spec = importlib.util.spec_from_file_location("network", pathlib.Path(__file__).parents[1] / "qml" / "network.py")
network = importlib.util.module_from_spec(spec)
spec.loader.exec_module(network)

OLD = {"ipv4.dns": "", "ipv4.ignore-auto-dns": "no", "ipv6.dns": "", "ipv6.ignore-auto-dns": "no", "connection.dns-over-tls": "-1"}


class Parsing(unittest.TestCase):
    def test_ping(self):
        self.assertEqual(network.parse_ping("64 bytes from 1.1.1.1: icmp_seq=3 ttl=57 time=11.9 ms"), (3, 11.9))
        self.assertEqual(network.parse_ping("no answer yet for icmp_seq=4"), (4, None))
        self.assertEqual(network.parse_ping("From 10.0.0.2 icmp_seq=5 Destination Host Unreachable"), (5, None))
        self.assertIsNone(network.parse_ping("PING 1.1.1.1 (1.1.1.1) 56(84) bytes of data."))

    def test_summary(self):
        self.assertEqual(network.summary([10, 12, None, 11]), {"n": 4, "lost": 1, "ms": 11, "jitter": 1.5})
        self.assertEqual(network.summary([]), {"n": 0, "lost": 0, "ms": None, "jitter": None})

    def test_route(self):
        self.assertEqual(network.parse_route('[{"dev":"e0","gateway":"10.0.0.1","prefsrc":"10.0.0.2"}]'),
                         {"dev": "e0", "ip": "10.0.0.2", "gateway": "10.0.0.1"})
        self.assertIsNone(network.parse_route(""))

    def test_dns_id(self):
        self.assertEqual(network.dns_id(OLD), "auto")
        for key in network.PRESETS:
            self.assertEqual(network.dns_id(network.wanted(key, {}, True)), key)
            self.assertEqual(network.dns_id(network.wanted(key, {"ipv6.method": "disabled"}, False)), key)
        self.assertEqual(network.dns_id({"ipv4.dns": "10.0.0.9", "ipv4.ignore-auto-dns": "yes"}), "custom")
        # the provider's servers still in the mix is not the preset
        self.assertEqual(network.dns_id({"ipv4.dns": "9.9.9.9", "ipv4.ignore-auto-dns": "no"}), "custom")


class Changing(unittest.TestCase):
    def change(self, works):
        with tempfile.TemporaryDirectory() as d, \
             mock.patch.multiple(network, STATE=d, BEFORE=d + "/b.json", resolved=lambda: True,
                                 link=lambda: {"uuid": "u", "dev": "e0"}, reaches=lambda *a: True,
                                 properties=lambda u, f: dict(OLD) if f == network.FIELDS else {},
                                 resolves=lambda *a: works), \
             mock.patch.object(network, "put", return_value="") as put:
            error = network.set_dns("quad9")
            return error, [c.args[1] for c in put.call_args_list], network.before()

    def test_works(self):
        error, puts, saved = self.change(True)
        self.assertEqual((error, len(puts), saved), ("", 1, {"u": OLD}))

    def test_failure_puts_the_old_servers_back(self):
        error, puts, _ = self.change(False)
        self.assertTrue(error)
        self.assertEqual(puts[-1], OLD)


if __name__ == "__main__":
    unittest.main()
