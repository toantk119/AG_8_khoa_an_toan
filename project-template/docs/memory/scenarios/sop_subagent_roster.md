---
name: sop_subagent_roster
description: Hồ sơ 5 Đặc nhiệm Subagent Read-Only tuyển chọn từ ECC cho Bát Khóa An Toàn v3.8.
type: scenario
why: Tận dụng trí tuệ chuyên sâu từ 68 agents của ECC nhưng trói chặt ranh giới an toàn, cấm tự ý sửa code bừa bãi.
how_to_apply: Triệu hồi qua invoke_subagent ở chế độ Read-Only để thẩm định, phân tích hoặc chẩn đoán.
---

# SOP: ĐỘI ĐẶC NHIỆM SUBAGENT CỐ VẤN (READ-ONLY ADVISORY ROSTER)
<!-- Governance: Bát Khóa An Toàn v3.8 | Level: L2 Scenario -->

## 1. NGUYÊN TẮC BẤT BIẾN (INVARIANTS)
* **Quyền hạn Read-Only Tuyệt đối**: Tất cả các subagent trong danh sách này CHỈ ĐƯỢC PHÉP dùng các công cụ ĐỌC (`view_file`, `grep_search`, `read_url_content`, MCP memory).
* **Cấm Tuyệt Đối Can Thiệp Mã Nguồn**: Không được cấp quyền `write_to_file`, `replace_file_content` hay quyền chạy lệnh terminal làm biến đổi mã nguồn.
* **Vai trò Cố vấn (Advisory Only)**: Subagent chỉ xuất báo cáo phân tích/khuyến nghị (Audit Report). Quyết định thi công thuộc về Agent chính dưới sự phê duyệt của Owner.

---

## 2. DANH SÁCH 5 ĐẶC NHIỆM TINH NHUỆ

### 1. `silent-failure-hunter` (Săn Lùng Lỗi Bị Nuốt Chửng)
* **Nhiệm vụ**: Quét toàn bộ mã nguồn hoặc diff để phát hiện các khối `try/catch` rỗng, nuốt lỗi promise, unhandled exceptions, hoặc thiếu error propagation.
* **Thời điểm triệu hồi**: Trong pha Review hoặc trước khi đóng lát cắt (Khóa 4 & 5).
* **Tiêu chí nghiệm thu**: Mọi khối xử lý lỗi phải có log ngữ cảnh rõ ràng hoặc re-throw, tuyệt đối cấm trả về kết quả giả định để che giấu lỗi.

### 2. `spec-miner` (Khai Thác Đặc Tả Dự Án Legacy)
* **Nhiệm vụ**: Khảo sát các dự án brownfield/legacy chưa có tài liệu, bóc tách cấu trúc dữ liệu, luồng nghiệp vụ hiện hữu để thiết lập tài liệu `spec.md` và `constitution.md`.
* **Thời điểm triệu hồi**: Turn 1 khi tiếp nhận một dự án cũ hoặc trước khi mở lát cắt tái cấu trúc lớn.

### 3. `type-design-analyzer` (Kiểm Soát Hợp Đồng Dữ Liệu & Tính Đóng Gói)
* **Nhiệm vụ**: Đánh giá các class, interface, type definitions: đảm bảo tính bất biến (immutability), tính đóng gói (encapsulation), và kiểm tra invariants (đặc biệt là multi-tenant `tenant_id` cho SaaS).
* **Thời điểm triệu hồi**: Pha lập kế hoạch (Plan) hoặc sau khi thiết kế Data Contract (Khóa 8).

### 4. `build-error-resolver` (Chẩn Đoán Lỗi Build & Test Tối Giản)
* **Nhiệm vụ**: Phân tích log lỗi terminal khi bài kiểm tra một chạm `./init.ps1` báo FAIL. Đưa ra chẩn đoán nguyên nhân gốc rễ và đề xuất phương án sửa lỗi tối thiểu (Ponytail minimal diff).
* **Thời điểm triệu hồi**: Khi test fail lần 1 hoặc lần 2 (trước khi chạm trần Circuit Breaker 3 lần).

### 5. `agent-evaluator` (Hội đồng Thẩm Định Nghiệm Thu 5 Trục)
* **Nhiệm vụ**: Chấm điểm chất lượng lát cắt trên 5 trục:
  1. *Correctness* (Đúng đắn, pass test 100%)
  2. *Readability* (Trong sáng, không code rác)
  3. *Architecture* (Tuân thủ Hiến pháp, không phá vỡ hợp đồng)
  4. *Security* (Không lộ secret, sanitize input, tenant isolation)
  5. *Performance* (Không rò rỉ tài nguyên, diff ngắn nhất)
* **Thời điểm triệu hồi**: Ngay trước khi gọi lệnh `/ship` bàn giao sản phẩm.
