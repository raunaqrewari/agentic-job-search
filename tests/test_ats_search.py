"""Unit tests for tools/ats-search.py — parsing only, no network.

Each board's parser is fed a representative JSON fixture and asserted to
produce the common schema. Run: python3 -m unittest discover -s tests
"""
import importlib.util
import os
import unittest

# Load the hyphenated module by path (can't `import ats-search`).
_HERE = os.path.dirname(os.path.abspath(__file__))
_MOD_PATH = os.path.join(_HERE, "..", "tools", "ats-search.py")
_spec = importlib.util.spec_from_file_location("ats_search", _MOD_PATH)
ats = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(ats)


GREENHOUSE = {"jobs": [
    {"id": 4567, "title": "Staff Product Manager, Evals",
     "updated_at": "2026-06-01T10:00:00Z",
     "location": {"name": "Remote - US"},
     "absolute_url": "https://job-boards.greenhouse.io/acme/jobs/4567",
     "departments": [{"name": "Product"}]},
]}

ASHBY = {"jobs": [
    {"id": "abc-123", "title": "Senior AI PM", "location": "San Francisco",
     "department": "AI", "team": "Platform", "isListed": True,
     "publishedDate": "2026-05-20", "jobUrl": "https://jobs.ashbyhq.com/acme/abc-123"},
    {"id": "hidden-9", "title": "Unlisted role", "isListed": False,
     "jobUrl": "https://jobs.ashbyhq.com/acme/hidden-9"},
]}

LEVER = [
    {"id": "uuid-1", "text": "Principal PM, Agents",
     "categories": {"location": "New York", "team": "Product", "commitment": "Full-time"},
     "hostedUrl": "https://jobs.lever.co/acme/uuid-1", "createdAt": 1717200000000},
]


class TestParsers(unittest.TestCase):
    def test_greenhouse(self):
        recs = ats.parse_greenhouse(GREENHOUSE)
        self.assertEqual(len(recs), 1)
        r = recs[0]
        self.assertEqual(r["ats"], "greenhouse")
        self.assertEqual(r["id"], "4567")                 # coerced to str
        self.assertEqual(r["title"], "Staff Product Manager, Evals")
        self.assertEqual(r["location"], "Remote - US")
        self.assertEqual(r["department"], "Product")
        self.assertTrue(r["url"].endswith("/jobs/4567"))

    def test_ashby_skips_unlisted(self):
        recs = ats.parse_ashby(ASHBY)
        self.assertEqual(len(recs), 1)                     # hidden-9 dropped
        r = recs[0]
        self.assertEqual(r["ats"], "ashby")
        self.assertEqual(r["id"], "abc-123")
        self.assertEqual(r["location"], "San Francisco")
        self.assertEqual(r["department"], "AI")            # department preferred over team

    def test_lever(self):
        recs = ats.parse_lever(LEVER)
        self.assertEqual(len(recs), 1)
        r = recs[0]
        self.assertEqual(r["ats"], "lever")
        self.assertEqual(r["id"], "uuid-1")
        self.assertEqual(r["title"], "Principal PM, Agents")
        self.assertEqual(r["location"], "New York")
        self.assertEqual(r["department"], "Product")

    def test_common_schema_keys(self):
        for recs in (ats.parse_greenhouse(GREENHOUSE), ats.parse_ashby(ASHBY), ats.parse_lever(LEVER)):
            for r in recs:
                self.assertEqual(set(r), {"ats", "id", "title", "location", "department", "url", "updated"})

    def test_empty_and_missing_fields(self):
        self.assertEqual(ats.parse_greenhouse({}), [])
        self.assertEqual(ats.parse_greenhouse({"jobs": []}), [])
        # a greenhouse job with no location/departments still yields a clean record
        r = ats.parse_greenhouse({"jobs": [{"id": 1, "title": "PM"}]})[0]
        self.assertIsNone(r["location"])
        self.assertIsNone(r["department"])


class TestUrls(unittest.TestCase):
    def test_board_urls_have_slug_placeholder(self):
        for ats_name, tmpl in ats.BOARD_URL.items():
            self.assertIn("{slug}", tmpl)
            self.assertIn(ats_name, ats.DISPATCH)

    def test_dispatch_covers_board_urls(self):
        self.assertEqual(set(ats.DISPATCH), set(ats.BOARD_URL))


if __name__ == "__main__":
    unittest.main()
