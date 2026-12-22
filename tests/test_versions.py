"""Engine versions: the Makefile's pins, the configs' choice and its override."""

import os
from pathlib import Path
import re
import subprocess
import unittest
from unittest import mock

from capability_check import resolve_shell_config

REPO = Path(__file__).resolve().parents[1]
RUNTIMES = {"splash": "SPLASH", "ds4": "DS4", "kapitsa": "KAPITSA", "ollama": "OLLAMA"}
PINS = {"SPLASH": ("SPLASH_ARCHIVE_SHA256",), "DS4": ("DS4_PATCH",),
        "KAPITSA": ("KAPITSA_ARCHIVE_SHA256", "KAPITSA_SOURCE_COMMIT"),
        "OLLAMA": ("OLLAMA_ARCHIVE_SHA256",)}


def make(*names, **variables):
    """The Makefile's values of names, with variables exported by the user."""
    drop = re.compile(r"MAKE|MFLAGS|MODEL$|(%s)_" % "|".join(PINS))
    env = {key: value for key, value in os.environ.items() if not drop.match(key)}
    rule = "show:\n" + "".join(f"\t@echo '$({name})'\n" for name in names)
    done = subprocess.run(["make", "-s", "-f", "Makefile", "-f", "-", "show"], cwd=REPO,
                          input=rule, env={**env, **variables}, text=True,
                          capture_output=True, check=True)
    return done.stdout.splitlines()


def declared(runtime, conf):
    name = f"{RUNTIMES[runtime]}_VERSION"
    with mock.patch.dict(os.environ, {name: ""}):
        return resolve_shell_config(conf, (name,))[name]


class VersionsTest(unittest.TestCase):
    def test_at_most_three_versions_each_with_its_pin(self):
        for prefix, pins in PINS.items():
            versions = make(f"{prefix}_VERSIONS")[0].split()
            self.assertIn(len(versions), (1, 2, 3), prefix)
            for version in versions:
                with self.subTest(prefix=prefix, version=version):
                    for value in make(*pins, **{f"{prefix}_VERSION": version}):
                        if prefix == "DS4":
                            self.assertTrue(Path(value).is_file())
                        else:
                            self.assertRegex(value, r"^[0-9a-f]{40}([0-9a-f]{24})?$")

    def test_every_config_names_a_listed_version(self):
        for runtime, prefix in RUNTIMES.items():
            versions = make(f"{prefix}_VERSIONS")[0].split()
            for conf in sorted((REPO / runtime / "models").glob("*.conf")):
                with self.subTest(runtime=runtime, conf=conf.stem):
                    self.assertIn(declared(runtime, conf), versions)

    def test_the_config_chooses_and_an_exported_version_or_latest_wins(self):
        for runtime, prefix in RUNTIMES.items():
            name = f"{prefix}_VERSION"
            conf = min((REPO / runtime / "models").glob("*.conf"))
            model = conf.stem
            newest = make(f"{prefix}_VERSIONS")[0].split()[0]
            with self.subTest(runtime=runtime):
                self.assertEqual(make(name, MODEL=model), [declared(runtime, conf)])
                self.assertEqual(make(name, MODEL=model, **{name: "0.0.1"}), ["0.0.1"])
                self.assertEqual(make(name, MODEL=model, **{name: "latest"}), [newest])
                self.assertEqual(make(name), [""])

    def test_an_unlisted_version_needs_its_pin(self):
        for prefix, (pin, *_) in PINS.items():
            version = {f"{prefix}_VERSION": "0.0.1"}
            with self.subTest(prefix=prefix):
                self.assertEqual(make(pin, **version), [""])
                self.assertEqual(make(pin, **version, **{pin: "/pin"}), ["/pin"])

    def test_a_ds4_version_may_be_a_second_patch_on_its_commit(self):
        commit = "3ac9b79bea2dbd8375c47ddf347fe35535197038"
        for version in (commit, f"{commit}-2"):
            done = subprocess.run(
                ["bash", "-c", 'source ds4/lib.sh; echo "${DS4_COMMIT} ${DS4_SRC##*/}"'], cwd=REPO,
                env={**os.environ, "DS4_VERSION": version, "DS4_SRC": ""},
                text=True, capture_output=True, check=True)
            self.assertEqual(done.stdout.split(), [commit, version])


if __name__ == "__main__":
    unittest.main()
