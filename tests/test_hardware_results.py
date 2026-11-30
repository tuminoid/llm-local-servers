"""The docs/hardware page tables are the renderer's output from their records."""

from pathlib import Path
import unittest

import results_record

REPO = Path(__file__).resolve().parents[1]
HERE = REPO / "docs" / "hardware"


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


if __name__ == "__main__":
    unittest.main()
