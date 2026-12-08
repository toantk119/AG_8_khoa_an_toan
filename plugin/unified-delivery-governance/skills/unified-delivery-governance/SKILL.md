---
name: unified-delivery-governance
description: Quy trình Bát Khóa An Toàn (Unified Delivery Governance v3.9.3 — Lean Governance & Strict Runtime Enforcement). Hỗ trợ chế độ vận hành kép (Interactive Lean mặc định & Multi-Agent OAEP có điều kiện), khóa cứng phạm vi Fail-Closed Allowlist ở tầng thực thi (PreToolUse), hồ sơ dự án tinh gọn và kiểm thử dựa trên kết quả thực tế.
---

# UNIFIED DELIVERY GOVERNANCE (BÁT KHÓA AN TOÀN v3.9.3)

Khung quản trị bàn giao phần mềm tinh gọn kết hợp khóa cưỡng chế phạm vi tại tầng thực thi (`PreToolUse`) và kiểm chứng dựa trên bằng chứng thực tế.

## 8 Khóa An Toàn Cốt Lõi (v3.9.3)

1. **Khóa 1 — Quản Trị Lát Cắt, Chế Độ Vận Hành Kép & Vạch Đỏ Context**:
   - Thực hiện từng lát cắt độc lập (Single Slice), có kiểm thử và phương án hoàn nguyên rõ ràng.
   - Pha hoạch định (`/spec`, `/plan`): Chế độ Read-Only, kích hoạt `.planning_quarantine`, dừng gọi tool ngay sau khi tạo tài liệu (Hard Stop) và chờ Owner duyệt trực tiếp.
   - **Dual-Mode Execution**:
     - `INTERACTIVE_LEAN` (Mặc định làm việc 1-1): Không đo độ trễ, không bật hộp thoại chọn tác nhân, không sinh hợp đồng trung gian; đi gọn theo *Chốt `active_allowlist` $\rightarrow$ Thực thi $\rightarrow$ `./init.ps1` $\rightarrow$ Báo cáo*.
     - `MULTI_AGENT_OAEP` (Khi gọi `/build auto`, `/teamwork` hoặc lát cắt phân rã đa module): Thăm dò độ trễ API, chọn tác nhân qua `ask_question`, phối hợp 3 vai trò (Architect $\rightarrow$ Coder trần 4,000 tokens $\rightarrow$ Reviewer) qua `.agent_task_prompt.md`.
   - **Vạch Đỏ Ngữ Cảnh**: File > 1,000 LOC hoặc phiên > 70% Context Window $\rightarrow$ Bật `Refactor Gate` phân rã module trước khi thêm tính năng.
   - **Hồ Sơ Dự Án Tinh Gọn (2B)**: Toàn văn 8 Khóa chỉ đặt tại Global Plugin; `AGENTS.md` cấp dự án giữ $\le 50$ dòng (tóm tắt chốt cốt lõi + đặc thù dự án).

2. **Khóa 2 — Khóa Cứng Phạm Vi Tầng Thực Thi (Fail-Closed Allowlist 1B)**:
   - Tại các dự án có quản trị Bát Khóa (`docs/constitution.md` hoặc `.slice_journal`), cổng `pre_tool_guard.ps1` chặn (`deny`) thao tác sửa tệp nếu chưa có `active_allowlist` đang `IN_PROGRESS` trong `.slice_journal` hoặc tệp nằm ngoài danh sách; đối chiếu `git diff --stat` trước khi đóng lát cắt.

3. **Khóa 3 — Phân Tích Vùng Ảnh Hưởng (Blast Radius)**:
   - Quét điểm gọi và đánh giá tác động 6 chiều (Code, Data, Runtime, UI, External, Behavior) trước khi chốt `active_allowlist`.

4. **Khóa 4 — An Toàn Hồi Quy & Kịch Bản Kiểm Thử Một Chạm**:
   - Duy trì `./init.ps1` hoặc `./init.sh` (< 40 dòng); khi sửa lỗi áp dụng Prove-It (test `FAIL` trước $\rightarrow$ sửa code sang `PASS` $\rightarrow$ chạy kiểm thử tổng thể).

5. **Khóa 5 — Báo Cáo Dựa Trên Kết Quả Thực Tế**:
   - Báo cáo theo đầu ra terminal và tệp trên đĩa; nêu lỗi ngay đầu phản hồi (Fail-First); dùng ngôn từ thực tế, tránh từ ngữ phóng đại.

6. **Khóa 6 — Nguồn Sự Thật & Bộ Nhớ Bốn Tầng**:
   - Đọc `docs/PROJECT_STATE.md` đầu phiên, cập nhật tiến độ cuối mỗi lát cắt, đẩy log dài ra `scratch/refs/`.

7. **Khóa 7 — Độ Phức Tạp Tối Thiểu (Ponytail Minimalism)**:
   - Ưu tiên stdlib và nền tảng sẵn có, hạn chế thêm dependency ngoài, giữ diff ngắn gọn.

8. **Khóa 8 — Quản Trị Hợp Đồng & Tính Nhất Quán**:
   - Bảo toàn Data/API Contracts, phân vùng Multi-Tenant, bảo vệ Secrets, gán `null`/`UNKNOWN` khi thiếu dữ liệu xác thực.
