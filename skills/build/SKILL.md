---
name: build
description: >-
  Thi công mã nguồn theo lát cắt độc lập (Incremental Implementation & TDD) chuẩn Bát Khóa An Toàn v3.9.3.
  Hỗ trợ Chế độ Tương tác Tinh gọn (INTERACTIVE_LEAN mặc định cho làm việc 1-1) và Chế độ Điều phối Đa tác nhân
  (MULTI_AGENT_OAEP cho /build auto hoặc lát cắt đa module), kết hợp khóa phạm vi Fail-Closed Allowlist qua .slice_journal.
---

# Kỹ Năng: Thi Công Mã Nguồn Lũy Tiến & Chế Độ Vận Hành Kép (/build & /build auto)
<!-- Standards: Incremental Implementation x Bát Khóa An Toàn v3.9.3 (Dual-Mode & Strict Fail-Closed Runtime Guard) -->

Kỹ năng này chuyển hóa tài liệu hoạch định (`spec.md`, `implementation_plan.md`) thành mã nguồn hoạt động thực tế trên đĩa, tuân thủ khóa cứng phạm vi `active_allowlist` tại tầng thực thi (`PreToolUse`), kiểm thử TDD/Prove-It và báo cáo dựa trên bằng chứng.

---

## 1. Hai Chế Độ Vận Hành (Dual-Mode Execution — v3.9.3)

1. **`INTERACTIVE_LEAN` (Chế độ Tương tác Tinh gọn — Mặc định cho `/build` làm việc 1-1)**:
   - Thực hiện **đúng 1 lát cắt** đã được Owner duyệt phạm vi.
   - Không bắt buộc thăm dò độ trễ API, không bật hộp thoại chọn tác nhân và không sinh `.agent_task_prompt.md`.
   - Với `TIER_1_FAST` ($< 50$ LOC): miễn `spec.md` độc lập và miễn các bản ghi trạng thái phụ; chỉ cần mở `active_allowlist` trong `.slice_journal` $\rightarrow$ thực thi $\rightarrow$ chạy `./init.ps1` $\rightarrow$ đối chiếu `git diff --stat` $\rightarrow$ đóng lát cắt và báo cáo cho Owner.

2. **`MULTI_AGENT_OAEP` (Chế độ Điều phối Đa tác nhân — Kích hoạt khi chạy `/build auto`, `/teamwork`, hoặc lát cắt phân rã nhiều module)**:
   - Dành cho các tính năng quy mô lớn (`TIER_2_GOVERNED`, đã có `spec.md` và `implementation_plan.md`).
   - Thực hiện thăm dò độ trễ API thực tế (Active Latency Probe 1 token) và mở `ask_question` để Owner chọn tác nhân thi công (DeepSeek qua Aider CLI, OpenAI Codex CLI, OpenClaw, hoặc Antigravity).
   - Khi giao cho tác nhân ngoài: đóng gói nhiệm vụ vào `.agent_task_prompt.md` (OAEP) với trần sinh mã $\le 4,000$ output tokens/lượt; trong `/build auto`, lặp tuần tự từng task kèm commit riêng và tự ngắt qua Circuit Breaker nếu gặp lỗi quá 3 lần.

---

## 2. Tiền Điều Kiện Trước Khi Thi Công (Pre-flight Gates)

1. **Gate 1 — Cửa Ải Đặc Tả & Kế Hoạch Theo Hạng Lát Cắt**:
   - *Tier 1 (`TIER_1_FAST`, $< 50$ LOC)*: Cần danh sách phạm vi Allowlist hoặc `implementation_plan.md` tinh gọn đã được Owner duyệt; không bắt buộc `spec.md` riêng.
   - *Tier 2 (`TIER_2_GOVERNED`)*: Phải có `spec.md` và `implementation_plan.md` đã được Owner phản hồi duyệt trực tiếp ("Duyệt", "Proceed", "Go", "Chốt").
2. **Gate 2 — Mở Khóa Phạm Vi Thực Thi (`active_allowlist` trong `.slice_journal`)**:
   - Ngay sau khi có lời duyệt của Owner, gỡ `.planning_quarantine` (nếu có) và ghi `.slice_journal` với `"status": "IN_PROGRESS"` cùng mảng `"active_allowlist"` chứa đúng các tệp được phép sửa để mở cổng Runtime `PreToolUse` (Phương án 1B).
   - Kiểm tra `git status --porcelain`; nếu có thay đổi chưa commit của các lát cắt trước, sao lưu bản gốc của các tệp trong Allowlist vào `scratch/` trước khi sửa để bảo đảm khả năng khôi phục an toàn.
3. **Gate 3 — Lựa Chọn Tác Nhân (Chỉ áp dụng khi ở chế độ `MULTI_AGENT_OAEP`)**:
   - Đo độ trễ DeepSeek API (< 2.0s ưu tiên DeepSeek qua Aider; > 4.0s hoặc lỗi ưu tiên Codex CLI / Antigravity) và gọi `ask_question` để Owner xác nhận tác nhân trước khi phát lệnh CLI.

---

## 3. Vòng Lặp Thi Công Nguyên Tử (The Atomic Task Loop)

```
1. ĐỌC TIÊU CHÍ NGHIỆM THU (AC) & MỞ ACTIVE_ALLOWLIST (.slice_journal)
   │
   ▼
2. KIỂM THỬ ĐỎ (RED Phase / Prove-It)
   │  - Viết test mô tả hành vi mới hoặc tái hiện bug -> Chạy ghi nhận kết quả FAIL thực tế
   ▼
3. TRIỂN KHAI MÃ NGUỒN TỐI GIẢN (Ponytail Minimalism)
   │  - Chỉ sửa các tệp nằm trong active_allowlist (cổng PreToolUse chặn tệp ngoài phạm vi)
   ▼
4. KIỂM THỬ HỒI QUY MỘT CHẠM (./init.ps1 hoặc ./init.sh)
   │  - Xác nhận bộ kiểm thử đạt PASS & đối chiếu git diff --stat khớp active_allowlist
   ▼
5. CẬP NHẬT TRẠNG THÁI & ĐÓNG CỔNG LÁT CẮT
      - Cập nhật docs/PROJECT_STATE.md (và tạo Git commit nguyên tử khi Owner yêu cầu / trong /build auto)
      - Đặt .slice_journal về "status": "COMPLETED", "active_allowlist": [] để khóa cổng thực thi
```

---

## 4. Chốt Chặn Khẩn Cấp (Stop Conditions & Circuit Breaker)

Dừng thi công và báo ngay cho Owner khi gặp một trong các tình huống sau:
1. **Max 3-Retry Failure**: Kịch bản `./init.ps1` chưa đạt sau 3 lần thử sửa liên tiếp $\rightarrow$ Khôi phục lại bản sạch từ Git/backup và báo cáo dòng lỗi thực tế.
2. **Spec Ambiguity**: Phát hiện điểm chưa rõ về nghiệp vụ (tuân thủ Zero-Speculation, không tự suy đoán).
3. **High-Risk Actions**: Thao tác đụng tới phân quyền/xác thực, thanh toán, xóa bảng/cột dữ liệu, xóa tệp hàng loạt hoặc thông tin bí mật (Secrets/API Keys) ngoài phạm vi đã duyệt.

---

## 5. Báo Cáo Nghiệm Thu (Evidence-Based Outcome Summary)

Báo cáo ngắn gọn dựa trên kết quả quan sát thực tế (nêu lỗi ở đầu nếu có bước chưa đạt, không dùng từ ngữ phóng đại):
- **Chế độ & Tác nhân**: [`INTERACTIVE_LEAN` | `MULTI_AGENT_OAEP` — Tên tác nhân]
- **Kết quả kiểm thử một chạm**: Đầu ra thực tế từ `./init.ps1` (`PASS` / `FAIL`).
- **Đối chiếu phạm vi**: Thống kê `git diff --stat` khớp `active_allowlist` và trạng thái `.slice_journal` đã đóng về `COMPLETED`.
