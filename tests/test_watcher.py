import contextlib
import io
import runpy
import unittest
from pathlib import Path
from unittest.mock import patch


SCRIPT = Path(__file__).resolve().parents[1] / "skills/babysit-pr/scripts/pr-wait"
Watcher = runpy.run_path(str(SCRIPT))["Watcher"]


class Readiness(unittest.TestCase):
    def setUp(self):
        self.pr = dict(state="OPEN", baseRefName="release", headRefOid="a" * 40,
                       viewer="me", comments={"nodes": []}, reviews={"nodes": []},
                       reviewThreads={"nodes": [], "pageInfo": {"hasPreviousPage": False}},
                       mergeStateStatus="CLEAN", isDraft=False, reviewDecision="APPROVED")
        self.checks = {"tests": {"bucket": "pass", "link": "ci"}}

    def watcher(self, required=(), until="ready"):
        with patch.object(Watcher, "load", return_value=None):
            w = Watcher("test/example", 1, until, 20)
        w.save = lambda: None
        w.fetch_pr = lambda: self.pr
        w.fetch_checks = lambda: self.checks
        w.required, w.base = set(required), "release"
        return w

    def poll(self, w, count=2):
        with contextlib.redirect_stdout(io.StringIO()) as out:
            try:
                for _ in range(count):
                    w.poll()
                    w.baseline = False
            except SystemExit as exit_status:
                return exit_status.code, out.getvalue()
        return None, out.getvalue()

    def test_human_review_without_bots(self):
        code, result = self.poll(self.watcher())
        self.assertEqual(code, 0)
        self.assertIn("ready on", result)

    def test_failed_bot_cannot_report_ready_or_green(self):
        for bot in ("Greptile", "Macroscope"):
            for required in ((), ("tests",)):
                for until in ("green", "ready"):
                    self.checks[bot] = {"bucket": "fail", "link": "review"}
                    code, result = self.poll(self.watcher(required, until))
                    self.assertEqual(code, 1)
                    self.assertIn(bot, result)
                    self.assertNotIn("ready on", result)
                    del self.checks[bot]

    def test_pending_bot_and_required_checks(self):
        self.assertIsNone(self.poll(self.watcher(["missing"]))[0])
        self.checks["Greptile"] = {"bucket": "pending"}
        w = self.watcher()
        self.assertIsNone(self.poll(w)[0])
        self.checks["Greptile"]["bucket"] = "pass"
        self.assertEqual(self.poll(w)[0], 0)

    def test_advisory_bot_is_optional_unless_required(self):
        self.checks["CodeRabbit"] = {"bucket": "fail", "link": "review", "description": ""}
        self.assertEqual(self.poll(self.watcher())[0], 0)
        self.assertEqual(self.poll(self.watcher(["CodeRabbit"]))[0], 1)

    def test_no_checks_has_bounded_unknown_result(self):
        self.checks.clear()
        w = self.watcher()
        self.assertIsNone(self.poll(w, 4)[0])
        code, result = self.poll(w, 1)
        self.assertEqual(code, 1)
        self.assertIn("unknown", result)

    def test_required_check_never_registered(self):
        w = self.watcher(["tests", "missing-lint"])
        self.assertIsNone(self.poll(w, 4)[0])
        code, result = self.poll(w, 1)
        self.assertEqual(code, 1)
        self.assertIn("missing-lint", result)

    def test_review_only_bot_must_cover_current_head(self):
        review = dict(author=dict(login="greptile-apps", __typename="Bot"),
                      commit=dict(oid="b" * 40))
        self.pr["reviews"]["nodes"].append(review)
        self.assertEqual(self.poll(self.watcher())[0], 1)
        review["commit"]["oid"] = self.pr["headRefOid"]
        self.assertEqual(self.poll(self.watcher())[0], 0)

    def test_push_during_check_read(self):
        w = self.watcher()
        self.assertIsNone(self.poll(w, 1)[0])
        w.fetch_pr = lambda: self.pr.copy()

        def raced_checks():
            self.pr.update(headRefOid="b" * 40, mergeStateStatus="BLOCKED")
            return self.checks

        w.fetch_checks = raced_checks
        self.assertIsNone(self.poll(w, 1)[0])
        self.assertEqual(self.poll(w)[0], 1)

    def test_new_head_requires_two_matching_observations(self):
        w = self.watcher()
        self.assertIsNone(self.poll(w, 1)[0])
        self.pr["headRefOid"] = "b" * 40
        self.assertIsNone(self.poll(w, 1)[0])
        self.assertEqual(self.poll(w, 1)[0], 0)

    def test_ready_checks_more_than_ci(self):
        for change in (dict(isDraft=True), dict(reviewDecision="CHANGES_REQUESTED"),
                       dict(reviewDecision="REVIEW_REQUIRED"), dict(mergeStateStatus="UNKNOWN"),
                       dict(mergeStateStatus="BEHIND"), dict(mergeStateStatus="BLOCKED"),
                       dict(reviewThreads={"nodes": [], "pageInfo": {"hasPreviousPage": True}})):
            with self.subTest(change=change), patch.dict(self.pr, change):
                self.assertEqual(self.poll(self.watcher())[0], 1)
                self.assertEqual(self.poll(self.watcher(until="green"))[0], 0)
