#!/usr/bin/env python3
"""Integration-test selection for the Flutter Android helper; no device needed."""
import json
import tempfile
import unittest
from pathlib import Path

import android

ROOT = Path(__file__).resolve().parents[2]
TEST_MAP = {
    "smoke_test.dart": ["lib/app/"],
    "exam_editor_test.dart": ["lib/features/exam_editor/", "lib/data/"],
    "export_pdf_test.dart": ["lib/features/export/", "lib/core/pdf/"],
}


class SelectionTests(unittest.TestCase):
    def test_feature_change_runs_its_test_plus_smoke(self):
        self.assertEqual(android.select_tests(TEST_MAP, ["lib/features/export/export_screen.dart"]),
                         ["export_pdf_test.dart", "smoke_test.dart"])

    def test_unrelated_change_runs_smoke_only(self):
        self.assertEqual(android.select_tests(TEST_MAP, ["docs/backlog.md"]), ["smoke_test.dart"])

    def test_edited_integration_test_runs_itself(self):
        self.assertIn("exam_editor_test.dart", android.select_tests(TEST_MAP, ["integration_test/exam_editor_test.dart"]))

    def test_native_inputs_run_everything(self):
        for path in ("pubspec.yaml", "pubspec.lock", ".fvmrc", "android/app/build.gradle.kts", "integration_test/common/app.dart"):
            self.assertEqual(android.select_tests(TEST_MAP, [path]), sorted(TEST_MAP), path)

    def test_all_flag(self):
        self.assertEqual(android.select_tests(TEST_MAP, [], run_all=True), sorted(TEST_MAP))

    def test_test_name_normalizes(self):
        for arg in ("smoke", "smoke_test", "smoke_test.dart", "integration_test/smoke_test.dart"):
            self.assertEqual(android.test_name(arg), "smoke_test.dart")

    def test_repo_map_entries_point_to_files_once_the_app_exists(self):
        path = ROOT / "integration_test/tests.json"
        if not path.exists():
            self.skipTest("app not scaffolded yet (US-01 adds integration_test/tests.json)")
        test_map = json.loads(path.read_text(encoding="utf-8"))
        self.assertIn("smoke_test.dart", test_map)
        for test in test_map:
            self.assertTrue((ROOT / "integration_test" / test).is_file(), test)
        for file in (ROOT / "integration_test").glob("*_test.dart"):
            self.assertIn(file.name, test_map, f"{file.name} needs an entry in tests.json")


class RunOrderTests(unittest.TestCase):
    def test_last_failures_then_edited_then_rest(self):
        self.assertEqual(
            android.order_tests(["a_test.dart", "b_test.dart", "c_test.dart", "d_test.dart"],
                                ["integration_test/c_test.dart"], {"d_test.dart"}),
            ["d_test.dart", "c_test.dart", "a_test.dart", "b_test.dart"])

    def run_with_failure(self, **kw):
        ran = []

        def run_one(test):
            ran.append(test)
            return {"test": test, "passed": test != "b"}

        results, not_run = android.run_tests(["a", "b", "c"], run_one, **kw)
        return ran, results, not_run

    def test_first_failure_stops_and_lists_what_did_not_run(self):
        ran, results, not_run = self.run_with_failure()
        self.assertEqual((ran, not_run), (["a", "b"], ["c"]))
        self.assertFalse(results[-1]["passed"])

    def test_keep_going_runs_everything(self):
        ran, results, not_run = self.run_with_failure(keep_going=True)
        self.assertEqual((ran, not_run, len(results)), (["a", "b", "c"], [], 3))

    def test_previous_failures_reads_report_and_tolerates_bad_files(self):
        with tempfile.TemporaryDirectory() as tmp:
            report = Path(tmp) / "report.json"
            self.assertEqual(android.previous_failures(report), set())
            report.write_text("{broken", encoding="utf-8")
            self.assertEqual(android.previous_failures(report), set())
            report.write_text(json.dumps({"results": [{"test": "a", "passed": True}, {"test": "b", "passed": False}]}),
                              encoding="utf-8")
            self.assertEqual(android.previous_failures(report), {"b"})


class BuildTargetTests(unittest.TestCase):
    def test_device_abi_maps_to_flutter_target_platform(self):
        self.assertEqual(android.target_platform("x86_64\n"), "android-x64")
        self.assertEqual(android.target_platform("arm64-v8a"), "android-arm64")
        self.assertEqual(android.target_platform("armeabi-v7a"), "android-arm")

    def test_unknown_abi_builds_every_abi(self):
        for abi in ("", None, "mips"):
            self.assertIsNone(android.target_platform(abi))
            self.assertNotIn("--target-platform", android.build_command(None))

    def test_build_command_limits_to_one_platform(self):
        cmd = android.build_command("android-x64")
        self.assertEqual(cmd[-2:], ["--target-platform", "android-x64"])
        self.assertIn("--debug", cmd)


if __name__ == "__main__":
    unittest.main()
