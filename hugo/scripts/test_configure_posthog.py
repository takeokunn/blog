import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest


SCRIPT = Path(__file__).with_name("configure-posthog.py")
TEMPLATE = b"const config = null;\n"


class ConfigurePosthogTest(unittest.TestCase):
    def test_configuration_and_copy(self):
        valid = {"region": "us", "token": "phc_" + "Synthetic"}
        cases = [
            ("missing", None, None),
            ("empty", "", None),
            ("valid", json.dumps(valid), valid),
            ("invalid-json", "{", None),
            ("invalid-region", json.dumps({**valid, "region": "invalid"}), None),
            ("extra-field", json.dumps({**valid, "extra": True}), None),
        ] + [(f"array-depth-{depth}", "[" * depth + "]" * depth, None)
             for depth in (1, 1000, 16000)]
        for name, raw, expected in cases:
            with self.subTest(case=name), tempfile.TemporaryDirectory() as tmp:
                root = Path(tmp)
                (root / "result/ogp").mkdir(parents=True)
                (root / "result/posthog.js").write_bytes(TEMPLATE)
                (root / "result/ogp/example.png").write_bytes(b"synthetic image")
                env = {"PATH": os.environ.get("PATH", "")}
                if raw is not None:
                    env["BLOG_POSTHOG"] = raw
                result = subprocess.run([sys.executable, "-I", str(SCRIPT)], cwd=root,
                                        env=env, capture_output=True, text=True, timeout=15)
                self.assertEqual(result.returncode, 0, result.stderr)
                self.assertEqual((root / "site/ogp/example.png").read_bytes(), b"synthetic image")
                wanted = TEMPLATE if expected is None else (
                    "const config = " + json.dumps(expected) + ";\n").encode()
                self.assertEqual((root / "site/posthog.js").read_bytes(), wanted)


if __name__ == "__main__":
    unittest.main()
