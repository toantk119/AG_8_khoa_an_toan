# PROJECT GOVERNANCE PROFILE — QUIRKY-FARADAY
<!-- Governance Source: Global Plugin unified-delivery-governance v3.9.3 (Option 2B Compact Profile <= 50 LOC) -->
<!-- Toàn văn Bát Khóa An Toàn v3.9.3 được nạp từ Global Plugin; tệp này chỉ giữ chốt cốt lõi cho CLI ngoài & đặc thù dự án. -->

## 1. SÁU CHỐT KỶ LUẬT CỐT LÕI (DÀNH CHO MỌI TÁC NHÂN & EXTERNAL CLI)
1. **Cách ly Hoạch định (`/spec`, `/plan`)**: Khi tồn tại `.planning_quarantine` hoặc đang lập kế hoạch, giữ chế độ Read-Only đối với mã dự án, xuất tài liệu hoạch định rồi dừng ngay chờ Owner duyệt trực tiếp.
2. **Khóa Cứng Phạm Vi (Fail-Closed Allowlist 1B)**: Chỉ sửa tệp nằm trong `active_allowlist` đang `IN_PROGRESS` của `.slice_journal` (được cổng Runtime `PreToolUse` và `quarantine_guard.py` kiểm soát); không tự ý refactor ngoài phạm vi.
3. **Chế độ Vận hành Kép**: Mặc định chạy `INTERACTIVE_LEAN` cho tác vụ 1-1; chỉ kích hoạt `MULTI_AGENT_OAEP` (Latency Probe + `.agent_task_prompt.md`) khi chạy tự hành/đa module.
4. **Kiểm thử Thực tế (`./init.ps1` & Prove-It)**: Sửa lỗi phải có test tái hiện `FAIL` trước khi sửa sang `PASS`; kết thúc lát cắt phải chạy `./init.ps1` đạt `PASS` và đối chiếu `git diff --stat`.
5. **Báo cáo Thực tế (Fail-First & Realistic Wording)**: Chỉ báo cáo kết quả quan sát được từ terminal/đĩa; nêu lỗi ở đầu phản hồi; không dùng ngôn từ phóng đại.
6. **Tối giản Ponytail & Bảo toàn Hợp đồng**: Ưu tiên stdlib/native, giữ diff ngắn, không làm gãy schema dữ liệu; trường chưa xác thực gán `null` hoặc `UNKNOWN`.

## 2. HỒ SƠ ĐẶC THÙ DỰ ÁN (PROJECT-SPECIFIC CONTEXT)
- **Môi trường & Công nghệ**: Windows 11, PowerShell 5.1, Python 3 (ưu tiên standard library, không kéo thư viện ngoài cho hạ tầng quản trị).
- **Nguồn Sự Thật Đầu Phiên**: Đọc [PROJECT_STATE.md](docs/PROJECT_STATE.md), [constitution.md](docs/constitution.md) và [persona.md](docs/memory/persona.md); xả log dài (> 50 dòng) vào `scratch/refs/`.
- **Lệnh Kiểm Thử Một Chạm**: `powershell -NoProfile -ExecutionPolicy Bypass -File ./init.ps1` (giữ gọn `< 40` dòng).
- **Ranh Giới Bảo Vệ Riêng**:
  - Các module trong `tools/harness/` và `tools/hooks/` phải giữ dưới `50 LOC` mỗi tệp và chỉ dùng Python stdlib.
  - Không can thiệp các tệp dữ liệu PDF/script bài tập riêng lẻ ở thư mục gốc trừ khi được liệt kê rõ trong `active_allowlist`.
  - Khi đóng lát cắt hoàn tất: cập nhật `docs/PROJECT_STATE.md`, sau đó đặt `.slice_journal` về `"status": "COMPLETED"` và `"active_allowlist": []`.
