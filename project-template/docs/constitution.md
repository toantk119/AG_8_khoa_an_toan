# HIẾN PHÁP DỰ ÁN (CONSTITUTION)
<!-- Governance Standard: Unified Delivery Governance v3.9.3 — Lean Governance & Strict Runtime Enforcement Edition -->

## 1. NGUYÊN TẮC BẤT BIẾN (INVARIANTS)
* **Single Slice Delivery**: Chỉ thực hiện đúng một lát cắt công việc độc lập, có thể test và rollback được tại một thời điểm.
* **Bảo toàn Hợp đồng Giao tiếp**: Cấm tuyệt đối việc âm thầm làm gãy hợp đồng dữ liệu, API contracts và schema.

## 2. QUY CHUẨN CÔNG NGHỆ & RÀNG BUỘC CẤM
* **Tuân thủ Ponytail (Khóa 7)**: Tối ưu mã nguồn tối giản, tận dụng stdlib/native, diff ngắn nhất, không kéo thư viện thừa.
* **Kiểm thử một chạm (Khóa 4)**: Luôn trang bị kịch bản kiểm thử một chạm (`./init.ps1` hoặc `./init.sh`) dưới 20 dòng.

## 3. ĐIỀU KHOẢN PHỐI HỢP MCP (CODEBASE MEMORY PROTOCOL)
* **Quyền hạn Discovery Only**: `codebase-memory-mcp` giữ vai trò Radar dẫn đường (Semantic Search, Call Graph, Trace Path).
* **Nguyên tắc Ground Truth**: Tuyệt đối không thay thế file thật trên đĩa. Agent bắt buộc dùng `view_file` trước khi sửa code.
* **Cách ly An toàn Rollback**: Thư mục `.codebase_memory/` và `*.sqlite` bắt buộc nằm trong `.gitignore` để không chiếm file lock khi rollback Git.
* **Trần Timeout Anti-Hang**: Mọi truy vấn MCP phải phản hồi trong $\le 5$ giây; nếu vượt quá sẽ ngắt về tìm kiếm native.

## 4. QUY CHUẨN CLI HARNESS (CLI-ANYTHING PROTOCOL)
* **Quyền Hạn Boundary-Only**: CLI wrapper chỉ kích hoạt cho phần mềm bên ngoài (External/SaaS/Desktop) chưa có API/CLI native. Tuyệt đối cấm dùng cho code nội bộ dự án.
* **Tiêu chuẩn Ponytail Pruning**: Mọi file wrapper không vượt quá 50 dòng code (LOC), chỉ dùng Python standard library (`argparse`, `json`, `subprocess`, `sys`), cấm kéo dependency ngoài nặng nề.
* **Cách ly Ranh giới (Boundary Isolation)**: Toàn bộ wrapper đặt tại `tools/harness/`. Mọi cache/session/log tạm phải nằm trong `.gitignore`.
* **Phòng vệ Đóng kín (Fail-Closed Contract)**: Schema I/O phải cố định dạng JSON. Khi lỗi hoặc thiếu trường, bắt buộc trả về `UNKNOWN` hoặc mã lỗi, cấm phỏng đoán giá trị mặc định.

## 5. KIẾN TRÚC BỘ NHỚ PHÂN TẦNG & CONTEXT OFFLOADING (v3.7+)
* **Kim Tự Tháp 4 Tầng**: Cấu trúc bộ nhớ chuẩn của dự án từ cao xuống thấp:
  * `L3` → `docs/PROJECT_STATE.md` (Dashboard) + `docs/memory/persona.md` (Chân dung Owner)
  * `L2` → `docs/memory/scenarios/*.md` (SOP & Pattern đã kiểm nghiệm)
  * `L1` → `docs/memory/atoms/*.md` (Bài học & Sự thật nguyên tử)
  * `L0` → `docs/traces/` (Lưu vết tùy chọn)
* **Backward Compatibility**: File cũ ở `docs/memory/*.md` được nhận dạng như L1 Atom, không bị mất.
* **Context Offloading**: Log terminal > 50 dòng được xả tải ra `scratch/refs/step_<N>.log` (trong `.gitignore`). Context Agent chỉ nhận Mermaid Canvas ≤ 10 nodes + con trỏ `node_id`.
* **Fail-Closed Offloading**: Khi Exit Code ≠ 0, Agent BẮT BUỘC đọc log lỗi thực tế qua `view_file` trước khi đề xuất sửa. Cấm bỏ qua log với lý do "đã xả tải".

## 6. QUY CHUẨN TỰ ĐỘNG HÓA 3 KỸ THUẬT TINH HOA (SOP AUTOMATION)
* **Thẩm Vấn Lượng Hóa (`sop_quantified_interview`)**: Khi intent chưa đạt $\ge 85\%$ confidence, Agent tự động đưa ra giả thuyết và hỏi tối đa 3 câu đơn lẻ trọng tâm trong `/spec`. Cấm hỏi dàn trải.
* **Dẫn Nguồn Chuẩn Phiên Bản (`sop_source_driven_development`)**: Khi can thiệp framework/lib bên ngoài trong `/build`, Agent tự động đọc version từ file cấu hình trên đĩa và bắt buộc trích dẫn link doc chính thức (Cite Sources).
* **Hoàng Hôn Phân Tầng (`sop_tiered_sunset`)**: Tuyệt đối bảo toàn tương thích. Code nội bộ dọn dẹp theo Ponytail; Code thuộc kho dùng chung (`_DEV_HUB`) bắt buộc tuân thủ quy trình 4 bước (`Warn -> Soft -> Hard -> Tombstone`).

## 7. QUY CHUẨN CƠ GIỚI HÓA BÁT KHÓA v3.8 & NGUYÊN TẮC SAAS INVARIANTS
* **Khóa Vật Lý Vùng Cách Ly (Planning Quarantine Guard)**: Khi file `.planning_quarantine` tồn tại trên đĩa, Agent bị cấm tuyệt đối can thiệp mã nguồn cho đến khi nhận được cờ `.owner_approved` xác nhận từ Owner.
* **Bộ Ba Hook Runtime Tinh Gọn**:
  * `session_bootstrap.py`: Tự động thẩm định L3 Dashboard & Hiến pháp ở Turn 1.
  * `pre_compact.py`: Chụp snapshot bảo toàn ngữ cảnh trước compaction.
  * `quarantine_guard.py`: Canh gác ranh giới tệp tin trong suốt pha lập kế hoạch.
* **Cố Vấn Read-Only Tuyệt Đối**: Mọi subagent chuyên sâu (từ ECC Roster) chỉ đóng vai trò phân tích/thẩm định, cấm cấp quyền sửa code hoặc tự động commit.
* **Bất Biến Cho Dự Án SaaS (SaaS Invariants)**:
  * *Multi-Tenant Isolation*: Mọi query/logic dữ liệu bắt buộc gắn partition key (`tenant_id` / `org_id`). Cấm query xuyên tenant.
  * *Secret & Env Containment*: Tuyệt đối cấm hardcode secrets/endpoints; validate chặt chẽ qua Schema môi trường.
  * *No Breaking API Contracts*: Bảo toàn tính tương thích ngược cho API clients.

## 8. QUY CHUẨN THU NẠP & CHUYỂN HÓA PHẢN HỒI (FEEDBACK-TO-CODE INVARIANT)
* **Feedback Là Ground Truth**: Mọi phản hồi thực tế từ Owner và Khách hàng SaaS có tính xác thực cao hơn mọi giả định phòng lab.
* **Cơ Chế Ghi Vết L0 Bất Biến**: Phản hồi bắt buộc được lưu trữ tại `docs/traces/feedback_ledger.jsonl` qua công cụ `tools/hooks/feedback_recorder.py`.
* **Quy Trình Sàng Lọc 3 Nhóm**:
  * *Bug Thực Tế*: Bắt buộc chuyển hóa thành bài test Prove-It (RED trước GREEN) để khắc phục triệt để.
  * *Điểm Nghẽn UX*: Chuyển hóa thành tài liệu `/spec` cho lát cắt tiếp theo.
  * *Ý Tưởng Mới (Wishlist)*: Cách ly vào Backlog dự án, cấm tuyệt đối việc chèn ngang phá vỡ ranh giới Single Slice đang thi công.

## 9. QUY CHUẨN ĐIỀU PHỐI ĐA TÁC NHÂN & HỢP ĐỒNG OAEP (v3.9)
* **Phân Tách Context Bắt Buộc**: Đo đạc LOC/token trước khi giao việc. Tệp monolith (> 1,000 LOC) bắt buộc lập lát cắt phân rã kiến trúc thành các module < 500-1,000 LOC trước khi thi công.
* **Open Agent Execution Protocol (OAEP)**: Mọi nhiệm vụ chuyển giao cho Worker (Aider/DeepSeek, sub-Codex, OpenClaw) phải đóng gói qua tệp hợp đồng `.agent_task_prompt.md` chứa: Context Allowlist, Acceptance Criteria định lượng, và bài test Prove-It.
* **Orchestrator Độc Lập Nghiệm Thu**: Orchestrator không trực tiếp sửa code khi đã bàn giao cho Worker. Orchestrator nghiệm thu khách quan bằng `./init.ps1` và `git diff --stat` đối chiếu Allowlist.

## 10. QUY CHUẨN TINH GỌN & CƯỠNG CHẾ THỰC THI v3.9.3 (LEAN GOVERNANCE & FAIL-CLOSED 1B/2B)
* **Một Nguồn Quy Chuẩn & Hồ Sơ Dự Án Mỏng (Phương án 2B)**: Toàn văn 8 Khóa duy trì tại Global Plugin; `AGENTS.md` cấp dự án giữ $\le 50$ dòng (tóm tắt chốt cốt lõi cho CLI ngoài + đặc thù dự án) để giảm trùng lặp ngữ cảnh đầu phiên.
* **Chế Độ Vận Hành Kép (Dual-Mode)**: Mặc định vận hành ở `INTERACTIVE_LEAN` cho tác vụ 1-1; chỉ kích hoạt `MULTI_AGENT_OAEP` (Latency Probe, Agent Selector, `.agent_task_prompt.md`) khi chạy tự hành hoặc phân rã nhiều module.
* **Khóa Cứng Phạm Vi Tầng Thực Thi (Phương án 1B)**: Đối với dự án có quản trị Bát Khóa (`docs/constitution.md` hoặc `.slice_journal`), cổng `PreToolUse` (`pre_tool_guard.ps1`) chặn các thao tác sửa tệp dự án khi chưa có `active_allowlist` đang `IN_PROGRESS` trong `.slice_journal` hoặc khi tệp nằm ngoài danh sách đã duyệt.