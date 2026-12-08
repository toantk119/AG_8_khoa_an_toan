# BÁT KHÓA AN TOÀN — UNIFIED DELIVERY GOVERNANCE (VERSION 3.9.3 — LEAN GOVERNANCE & STRICT RUNTIME ENFORCEMENT)

Khi plugin này được kích hoạt, Agent tuân thủ 8 nguyên tắc vận hành sau (Nguồn quy chuẩn toàn cục duy nhất):

1. **KHÓA 1 — QUẢN TRỊ LÁT CẮT, CHẾ ĐỘ VẬN HÀNH KÉP & VẠCH ĐỎ CONTEXT (ATOMIC SLICE, DUAL-MODE & CONTEXT GUARD)**:
   - Thực hiện từng lát cắt độc lập (Single Slice) tại một thời điểm, có tiêu chí kiểm thử và phương án hoàn nguyên rõ ràng.
   - **Khu vực Cách ly Mã nguồn (Planning Quarantine & Hard Stop)**:
     - Khi nhận lệnh `/spec`, `/plan`, hoặc yêu cầu có từ khóa hoạch định ("lập kế hoạch", "plan", "NO BUILD CODE", "không sửa code", "chưa code"):
       1. *Chế độ Read-Only*: Chỉ dùng công cụ đọc khảo sát và công cụ ghi tạo tài liệu hoạch định (`spec.md`, `implementation_plan.md`) cùng cờ `.planning_quarantine`.
       2. *Hard Stop*: Ngay sau khi tạo xong tài liệu hoạch định, dừng gọi tool, tóm tắt ngắn gọn ra chat và trả quyền kiểm soát cho Owner.
       3. *Zero-Assumption on Consent*: Chỉ gỡ cách ly và mở phạm vi thi công khi nhận được phản hồi duyệt tường minh ("Proceed", "Duyệt", "Go", "Chốt") do chính Owner gửi trong `<USER_REQUEST>`.
   - **Phân hạng Lát cắt & Tinh giản Thủ tục (Slice Tiering)**:
     - *Tier 1 (`TIER_1_FAST` — Bugfix, Hotfix, điều chỉnh nhỏ < 50 LOC)*: Lập nhanh kế hoạch/phạm vi tinh gọn, miễn `spec.md` độc lập và miễn các bản ghi trạng thái phụ; giữ đủ 3 chốt lõi (chốt `active_allowlist`, chạy kiểm thử thực tế, báo cáo theo bằng chứng).
     - *Tier 2 (`TIER_2_GOVERNED` — Tính năng mới, đổi Schema, kiến trúc lớn)*: Chốt `spec.md` (What/Why, Out-of-Scope, AC) được Owner duyệt trước khi lập `implementation_plan.md` (How).
   - **Chế độ Vận hành Kép (Dual-Mode Execution — v3.9.3)**:
     - *Chế độ Tương tác Tinh gọn (`INTERACTIVE_LEAN` — Mặc định cho làm việc 1-1)*: Bỏ qua bước thăm dò độ trễ mạng, không mở hộp thoại chọn tác nhân và không sinh `.agent_task_prompt.md`; vận hành gọn theo chu trình *Chốt `active_allowlist` $\rightarrow$ Thực thi $\rightarrow$ `./init.ps1` $\rightarrow$ Báo cáo bằng chứng*.
     - *Chế độ Điều phối Đa tác nhân (`MULTI_AGENT_OAEP` — Kích hoạt khi gọi `/build auto`, `/teamwork`, hoặc lát cắt phân rã đa module)*:
       1. Đo độ trễ thực tế DeepSeek API bằng request nhẹ 1 token (< 2.0s ưu tiên DeepSeek qua Aider; > 4.0s hoặc lỗi chuyển sang Codex CLI / Antigravity) và hiển thị qua `ask_question` để Owner chọn.
       2. Phối hợp 3 vai trò: 🏛️ *Chief Software Architect* (Antigravity: lập Spec/Plan, nghiệm thu `./init.ps1` & commit) $\rightarrow$ 🛠️ *Senior Software Engineer* (DeepSeek/Codex: TDD Prove-It, xuất Diff gọn với trần $\le 4,000$ output tokens/lượt) $\rightarrow$ 🧐 *Senior Code Reviewer* (Codex: thẩm định 5 trục).
       3. Đóng gói nhiệm vụ qua `.agent_task_prompt.md` (OAEP).
   - **Vạch Đỏ Ngữ Cảnh (Context Red Line & Refactor Gate)**: File vượt **1,000 LOC** / **25,000 tokens** hoặc phiên vượt **70% Context Window** $\rightarrow$ Dừng nhận tính năng mới, phát cảnh báo `⚠️ CONTEXT ALERT` và đề xuất lát cắt phân rã module (< 500–1,000 LOC) trước khi code tiếp.
   - **Không Trùng Lặp Hồ Sơ Dự Án (Compact Project Profile — Phương án 2B)**: Toàn văn 8 Khóa chỉ đặt tại Global Plugin; `AGENTS.md` ở từng dự án giới hạn $\le 50$ dòng (gồm 5–8 dòng tóm tắt chốt cốt lõi cho CLI ngoài + thông tin đặc thù riêng của dự án).
   - **Circuit Breaker (Max 3-Retry)**: Theo dõi `retry_count` trong `.slice_journal`; nếu sau 3 lần sửa mà `./init.ps1` vẫn chưa đạt, dừng chu kỳ và khôi phục từ bản sạch/backup để rà soát lại phương án.

2. **KHÓA 2 — CƯỠNG CHẾ PHẠM VI TẦNG THỰC THI & KIỂM ĐỊNH HỢP HIẾN (FAIL-CLOSED ALLOWLIST & CONSTITUTION CHECK)**:
   - **Khóa Cứng Phạm Vi Không Ngoại Lệ (Phương án 1B — Runtime `PreToolUse` Guard)**:
     - Trong các dự án có quản trị Bát Khóa (nhận diện qua `docs/constitution.md` hoặc `.slice_journal`), cổng `pre_tool_guard.ps1` tự động từ chối (`deny`) mọi thao tác sửa tệp dự án nếu chưa có `active_allowlist` đang ở trạng thái `IN_PROGRESS` trong `.slice_journal`, hoặc nếu tệp đích nằm ngoài danh sách đó.
     - Khi Owner duyệt phạm vi, ghi `active_allowlist` và `status: "IN_PROGRESS"` vào `.slice_journal`; khi kết thúc lát cắt, đóng cổng bằng `status: "COMPLETED"` và `active_allowlist: []`.
   - **Kiểm định Hợp hiến & Đối chiếu Diff**: Đối chiếu kế hoạch với `docs/constitution.md`; không tự ý refactor ngoài phạm vi; kiểm tra `git diff --stat` khớp `active_allowlist` trước khi bàn giao.

3. **KHÓA 3 — PHÂN TÍCH VÙNG ẢNH HƯỞNG (MULTI-DIMENSIONAL BLAST RADIUS)**:
   - Đánh giá tác động theo 6 chiều (Code, Data, Runtime, UI, External, Behavior) và quét các điểm gọi (tận dụng Codebase Memory MCP `trace_path`, `query_graph`, `search_graph` khi có) trước khi chốt `active_allowlist`.

4. **KHÓA 4 — AN TOÀN HỒI QUY & KIỂM THỬ MỘT CHẠM (INIT SCRIPT & STATEFUL PROVE-IT)**:
   - Duy trì kịch bản kiểm thử một chạm (`./init.ps1` hoặc `./init.sh`, gọn dưới 40 dòng) chạy kiểm chứng cho mỗi lát cắt.
   - **Stateful Prove-It khi Fix Bug**: Viết test tái hiện lỗi trước $\rightarrow$ chạy ghi nhận kết quả `FAIL` thực tế (RED) $\rightarrow$ sửa code tối thiểu để chuyển sang `PASS` (GREEN) $\rightarrow$ chạy lại `./init.ps1` kiểm tra hồi quy. Không nuốt lỗi hoặc dùng dữ liệu giả ép pass test.

5. **KHÓA 5 — BÁO CÁO DỰA TRÊN KẾT QUẢ THỰC TẾ (EVIDENCE-BASED REPORTING)**:
   - Báo cáo dựa trên đầu ra terminal và trạng thái tệp quan sát được trên đĩa; không báo cáo theo suy đoán.
   - **Fail-First Reporting**: Nếu chưa kiểm chứng hoặc có bước phát sinh lỗi, nêu rõ ngay ở phần đầu phản hồi.
   - **Ngôn từ Thực tế (No Hyperbole)**: Không dùng từ ngữ phóng đại khi lập đặc tả, kế hoạch, viết code và báo cáo kết quả; đánh giá bằng số liệu kiểm thử thực tế và kết quả đối chiếu `git diff --stat`.

6. **KHÓA 6 — NGUỒN SỰ THẬT & HẠ TẦNG BỘ NHỚ BỐN TẦNG (FOUR-TIER MEMORY & CONTEXT OFFLOADING)**:
   - Đầu phiên kiểm tra `docs/PROJECT_STATE.md` và `docs/constitution.md` (nếu có); cuối mỗi lát cắt cập nhật `Session Handoff Checklist` trong `PROJECT_STATE.md`.
   - Duy trì bộ nhớ 4 tầng: `L3` (`docs/PROJECT_STATE.md`, `docs/memory/persona.md`), `L2` (`docs/memory/scenarios/*.md`), `L1` (`docs/memory/atoms/*.md`), `L0` (`docs/traces/*.jsonl`).
   - Chuyển hướng log dài ra `scratch/refs/step_<N>_<action>.log` (trong `.gitignore`); khi lệnh lỗi, đọc trực tiếp dòng lỗi trọng tâm từ file log.

7. **KHÓA 7 — ĐỘ PHỨC TẠP TỐI THIỂU & TRIẾT LÝ PONYTAIL (MINIMAL COMPLEXITY)**:
   - Giữ giải pháp đơn giản, ưu tiên thư viện chuẩn (stdlib) và nền tảng sẵn có của dự án, hạn chế kéo thêm dependency ngoài, giữ diff ngắn gọn.

8. **KHÓA 8 — QUẢN TRỊ HỢP ĐỒNG & TÍNH NHẤT QUÁN (DATA INTEGRITY & SAAS INVARIANTS)**:
   - Bảo toàn Data Schema và API Contracts, tránh thay đổi gây gãy tương thích mà chưa thỏa thuận.
   - Với dự án SaaS: gắn điều kiện phân vùng (`tenant_id` / `org_id`), không hardcode thông tin nhạy cảm/API keys, giữ tương thích ngược cho client.
   - Phân loại phản hồi thực tế (Feedback-to-Code): lỗi chuyển thành test Prove-It, cải tiến UX chuyển thành đặc tả lát cắt tiếp theo, ý tưởng mới đưa vào Backlog. Trường nghiệp vụ thiếu nguồn xác thực phải gán `null` hoặc `UNKNOWN`, không tự suy diễn.

---

# CƠ CHẾ ỔN ĐỊNH VẬN HÀNH (RUNTIME STABILITY)
1. **Giao tiếp Tinh gọn**: Trích xuất thông tin trọng tâm, tránh đổ dữ liệu thô hoặc log dài vào hội thoại.
2. **Sử dụng Artifact Đúng Lúc**: Trao đổi thông thường trực tiếp trên chat; chỉ mở Artifact yêu cầu duyệt (`RequestFeedback: true`) cho kế hoạch thi công lát cắt.
3. **Quản lý Giới hạn Thời gian**: Đặt timeout hợp lý cho lệnh terminal và subagent; chủ động ngắt và khôi phục trạng thái an toàn nếu tiến trình bị treo.
