"""Feedback Recorder Hook - Thu nạp phản hồi vào Sổ bộ L0 (Khóa 8).
Ponytail Standard: Python stdlib only, < 50 LOC.
"""
from pathlib import Path
from datetime import datetime, timezone
import argparse, json, sys

def record_feedback(source, category, severity, content, action_ref=""):
    root = Path(__file__).resolve().parent.parent.parent
    traces_dir = root / "docs" / "traces"
    traces_dir.mkdir(parents=True, exist_ok=True)
    ledger_file = traces_dir / "feedback_ledger.jsonl"

    entry = {
        "timestamp": datetime.now(timezone.utc).isoformat(),
        "source": source.upper(),
        "category": category.upper(),
        "severity": severity.upper(),
        "content": content.strip(),
        "status": "TRIAGED" if source.upper() == "CUSTOMER" else "RESOLVED",
        "action_ref": action_ref.strip()
    }

    with ledger_file.open("a", encoding="utf-8") as f:
        f.write(json.dumps(entry, ensure_ascii=False) + "\n")

    print(json.dumps({"status": "recorded", "ledger": str(ledger_file), "entry": entry}, indent=2))
    return 0

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Record feedback into L0 trace ledger.")
    parser.add_argument("--source", default="OWNER", choices=["OWNER", "CUSTOMER"])
    parser.add_argument("--category", default="GOVERNANCE", choices=["BUG", "UX_FRICTION", "FEATURE_REQUEST", "GOVERNANCE"])
    parser.add_argument("--severity", default="MEDIUM", choices=["CRITICAL", "HIGH", "MEDIUM", "LOW"])
    parser.add_argument("--content", required=True, help="Raw feedback message")
    parser.add_argument("--action-ref", default="", help="Linked commit or Slice ID")
    args = parser.parse_args()

    sys.exit(record_feedback(args.source, args.category, args.severity, args.content, args.action_ref))
