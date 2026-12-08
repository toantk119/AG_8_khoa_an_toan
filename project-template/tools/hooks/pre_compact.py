"""Pre-Compact Hook - Lưu giữ bộ nhớ trước khi nén Context (Khóa 6).
Ponytail Standard: Python stdlib only, < 50 LOC.
"""
from pathlib import Path
from datetime import datetime, timezone
import json, sys

def pre_compact():
    root = Path(__file__).resolve().parent.parent.parent
    state_file = root / "docs" / "PROJECT_STATE.md"
    journal_file = root / ".slice_journal"

    timestamp = datetime.now(timezone.utc).isoformat()
    journal_data = {}
    if journal_file.exists():
        try:
            journal_data = json.loads(journal_file.read_text(encoding="utf-8"))
        except Exception:
            pass

    checkpoint_note = f"\n<!-- PRE-COMPACT CHECKPOINT: {timestamp} | Slice: {journal_data.get('slice_id', 'N/A')} -->\n"
    if state_file.exists():
        content = state_file.read_text(encoding="utf-8")
        if "PRE-COMPACT CHECKPOINT" not in content:
            state_file.write_text(content + checkpoint_note, encoding="utf-8")

    result = {"status": "ok", "checkpoint_time": timestamp, "slice": journal_data.get("slice_id")}
    print(json.dumps(result, indent=2))
    return 0

if __name__ == "__main__":
    sys.exit(pre_compact())
