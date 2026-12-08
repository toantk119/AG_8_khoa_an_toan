"""Session Bootstrap Hook - Silent Bootstrapping Kép (Khóa 6).
Ponytail Standard: Python stdlib only, < 50 LOC.
"""
from pathlib import Path
import json, sys

def bootstrap():
    root = Path(__file__).resolve().parent.parent.parent
    state_file = root / "docs" / "PROJECT_STATE.md"
    const_file = root / "docs" / "constitution.md"
    quarantine = root / ".planning_quarantine"

    errors = []
    if not state_file.exists() or state_file.stat().st_size == 0:
        errors.append("Missing or empty docs/PROJECT_STATE.md")
    if not const_file.exists() or const_file.stat().st_size == 0:
        errors.append("Missing or empty docs/constitution.md")

    status = "quarantined" if quarantine.exists() else "ready"
    result = {
        "status": "error" if errors else status,
        "quarantined": quarantine.exists(),
        "errors": errors,
        "root": str(root)
    }
    print(json.dumps(result, indent=2))
    return 0 if not errors else 1

if __name__ == "__main__":
    sys.exit(bootstrap())
