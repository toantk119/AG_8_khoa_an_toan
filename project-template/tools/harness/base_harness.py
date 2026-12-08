"""Base CLI Harness template complying with Ponytail and Fail-Closed contract."""
import argparse
import json
import sys


def run_command(action: str, payload: dict) -> dict:
    """Simulate or execute an external command with a strict JSON contract."""
    if action == "ping":
        return {"status": "ok", "action": action, "data": payload}
    if action == "echo":
        msg = payload.get("message")
        if msg is None:
            return {"status": "error", "error": "MISSING_PARAM", "field": "message"}
        return {"status": "ok", "message": msg}
    return {"status": "error", "error": "UNKNOWN_ACTION", "action": action}


def main():
    parser = argparse.ArgumentParser(description="Ponytail CLI Harness Runner")
    parser.add_argument("--action", required=True, help="Harness action to execute")
    parser.add_argument("--payload", default="{}", help="JSON payload string")
    args = parser.parse_args()

    try:
        data = json.loads(args.payload)
    except json.JSONDecodeError:
        print(json.dumps({"status": "error", "error": "INVALID_JSON"}), file=sys.stderr)
        sys.exit(1)

    result = run_command(args.action, data)
    print(json.dumps(result, ensure_ascii=False))
    sys.exit(0 if result.get("status") == "ok" else 1)


if __name__ == "__main__":
    main()
