# Bát Khóa An Toàn — Unified Delivery Governance (v3.9.3)

Bộ khung quản trị bàn giao cho AI Coding Agent theo triết lý **Ponytail Minimalism**, kết hợp **Chế độ Vận hành Kép (`INTERACTIVE_LEAN` / `MULTI_AGENT_OAEP`)** và **Cổng Cưỡng Chế Thực Thi Fail-Closed (`PreToolUse` Option 1B)**.

## Cấu trúc gói
- `plugin/unified-delivery-governance/`: Global Plugin cho Antigravity (`rules/AGENTS.md` v3.9.3, `hooks.json`, `scripts/pre_tool_guard.ps1`, `skills/unified-delivery-governance/SKILL.md`).
- `skills/build/`: Kỹ năng `/build` & `/build auto` đồng bộ chuẩn `v3.9.3`.
- `project-template/`: Bộ khung mẫu cấp dự án theo chuẩn **2B** (`AGENTS.md` $\le 50$ dòng, `init.ps1`, `tools/hooks/`, `tools/harness/base_harness.py`, `docs/constitution.md`, `docs/PROJECT_STATE.md`, `docs/memory/`, `.gitignore`).

## Cài đặt nhanh (Windows / PowerShell)
1. Sao chép `plugin/unified-delivery-governance` vào `~\.gemini\config\plugins\unified-delivery-governance`.
2. Sao chép `skills/build` vào `~\.gemini\config\skills\build`.
3. Khi áp dụng cho một dự án mới, sao chép nội dung trong `project-template/` vào thư mục gốc của dự án và chạy kiểm thử một chạm:
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File ./init.ps1
   ```
