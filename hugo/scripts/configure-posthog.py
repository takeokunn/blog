import json
import os
import pathlib
import re
import shutil

shutil.copytree("result", "site", copy_function=shutil.copyfile)
path = pathlib.Path("site/posthog.js")
try:
    config = json.loads(os.environ.get("BLOG_POSTHOG") or "{}")
except (ValueError, RecursionError):
    config = None
if (isinstance(config, dict) and set(config) == {"region", "token"}
        and config["region"] in ("us", "eu")
        and isinstance(config["token"], str)
        and re.fullmatch(r"phc_[a-zA-Z0-9]+", config["token"])):
    source = path.read_text()
    marker = "const config = null;"
    if source.count(marker) != 1:
        raise SystemExit("Unexpected analytics template")
    path.write_text(source.replace(marker, "const config = " + json.dumps(config) + ";"))
else:
    print("Article pageviews disabled")
