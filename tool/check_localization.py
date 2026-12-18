"""Check that both ARB catalogs have the same messages and placeholders."""
import json
from pathlib import Path
import re

root = Path(__file__).resolve().parents[1] / "lib/l10n"
catalogs = [json.loads((root / f"app_{locale}.arb").read_text()) for locale in ("en", "my")]
messages = [{k: v for k, v in catalog.items() if not k.startswith("@")} for catalog in catalogs]
assert messages[0].keys() == messages[1].keys(), "Catalog keys differ"
for key in messages[0]:
    placeholders = [set(re.findall(r"\{(\w+)\}", catalog[key])) for catalog in messages]
    assert placeholders[0] == placeholders[1], f"Placeholder mismatch: {key}"
print(f"Validated {len(messages[0])} paired messages")
