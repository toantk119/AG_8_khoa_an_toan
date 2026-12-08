"""Planning Quarantine & Fail-Closed Allowlist Guard (v3.9.3 - Khóa 1 & 2).
Ponytail Standard: Python stdlib only, < 50 LOC.
"""
from pathlib import Path
import argparse, json, subprocess, sys

def check_guard(target_file=None, pre_commit=False):
    root = Path(__file__).resolve().parent.parent.parent
    quarantine, approved, journal_file = root / ".planning_quarantine", root / ".owner_approved", root / ".slice_journal"
    plan_prefixes = [str(root / "docs"), str(root / "scratch"), str(journal_file)]

    def is_plan_allowed(p_str):
        p = Path(p_str).resolve()
        return p.name in ("implementation_plan.md", "spec.md", ".planning_quarantine") or any(str(p).startswith(px) for px in plan_prefixes)

    if quarantine.exists() and not approved.exists():
        if pre_commit:
            res = subprocess.run(["git", "diff", "--cached", "--name-only"], capture_output=True, text=True, cwd=root)
            blocked = [f.strip() for f in res.stdout.splitlines() if f.strip() and not is_plan_allowed(root / f.strip())]
            if blocked: print(f"[BLOCKED] Quarantine Active: {', '.join(blocked)}", file=sys.stderr); return 1
        elif target_file and not is_plan_allowed(target_file):
            print(f"[BLOCKED] Quarantine Active: {target_file}", file=sys.stderr); return 1
        elif not pre_commit and not target_file:
            print("[BLOCKED] Quarantine Active. Owner consent required.", file=sys.stderr); return 1
    elif target_file:
        p = Path(target_file if Path(target_file).is_absolute() else root / target_file).resolve()
        if not is_plan_allowed(p):
            data = json.loads(journal_file.read_text(encoding="utf-8-sig")) if journal_file.exists() else {}
            allow = [(Path(x) if Path(x).is_absolute() else root / x).resolve() for x in data.get("active_allowlist", [])]
            if data.get("status") != "IN_PROGRESS" or not any(p == a or a in p.parents for a in allow):
                print(f"[BLOCKED] Outside active_allowlist (1B): {target_file}", file=sys.stderr); return 1

    print(json.dumps({"status": "clean", "quarantined": False, "version": "3.9.3"}))
    return 0

if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--target-file"); ap.add_argument("--pre-commit", action="store_true")
    a = ap.parse_args()
    sys.exit(check_guard(a.target_file, a.pre_commit))
