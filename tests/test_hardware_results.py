"""The docs/hardware page tables are the renderer's output from their records."""

import importlib.util
import os
from pathlib import Path
import unittest
from unittest import mock

from capability_check import resolve_shell_config
import results_record

REPO = Path(__file__).resolve().parents[1]
HERE = REPO / "docs" / "hardware"
spec = importlib.util.spec_from_file_location("hardware_show", HERE / "show.py")
show = importlib.util.module_from_spec(spec)
spec.loader.exec_module(show)


class HardwareResultsTest(unittest.TestCase):
    def test_committed_pages_are_current(self):
        for path, text in results_record.pages(HERE).items():
            with self.subTest(page=path.name):
                self.assertEqual(path.read_text(), text, "run make results")

    def test_every_record_names_a_model_config(self):
        for path in sorted(HERE.glob("*.md")):
            for key in results_record.load(HERE, path.stem)["profiles"]:
                runtime, profile = key.split("/", 1)
                with self.subTest(record=key):
                    self.assertTrue((REPO / runtime / "models" / f"{profile}.conf").exists())

    def test_results_ran_on_the_version_their_config_names(self):
        # A profile moves to another engine version together with its results.
        for path in sorted(HERE.glob("*.md")):
            for key, record in results_record.load(HERE, path.stem)["profiles"].items():
                runtime, profile = key.split("/", 1)
                name = f"{runtime.upper()}_VERSION"
                with mock.patch.dict(os.environ, {name: ""}):
                    declared = resolve_shell_config(
                        REPO / runtime / "models" / f"{profile}.conf", (name,))[name]
                for part in ("session", "capability"):
                    measured = (record.get(part) or {}).get("runtime_version")
                    with self.subTest(record=key, part=part):
                        self.assertIn(measured, (None, declared))

    def test_this_mac_names_its_page(self):
        # sysctl's machdep.cpu.brand_string and hw.memsize on the measured Mac.
        self.assertTrue((HERE / f"{show.slug('Apple M5 Max', 128 * 2**30)}.md").exists())

    def test_shown_page_lists_every_measured_profile_in_plain_text(self):
        for path in sorted(HERE.glob("*.md")):
            text = "\n".join(show.show(path.read_text()))
            for key, record in results_record.load(HERE, path.stem)["profiles"].items():
                if record.get("session"):
                    with self.subTest(page=path.name, profile=key):
                        self.assertIn(key.split("/", 1)[1], text)
            for markup in ("|", "`", "**", "<"):
                with self.subTest(page=path.name, markup=markup):
                    self.assertNotIn(markup, text)

    def test_score_columns_stand_under_their_topic(self):
        lines = show.table([
            "| # | `score^2*s/h` 1x | Sessions/h | Sessions/h 1x | Vulns found |",
            "| --: | --: | --: | --: | --: |", "| 1 | 5.8 | 9.10 @2x | 5.78 | 39/40 |"])
        self.assertEqual(lines[0], "#  score^2*s/h  Sessions/h      " + show.VULNS)
        self.assertEqual(lines[1].split(), ["1x", "best", "1x", "Found"])
        self.assertEqual(lines[3].split(), ["1", "5.8", "9.10", "@2x", "5.78", "39"])


if __name__ == "__main__":
    unittest.main()
