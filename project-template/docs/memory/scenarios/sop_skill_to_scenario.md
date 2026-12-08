---
name: sop_skill_to_scenario
description: Quy trình chuyển hóa Skill ngoại vi (ECC) thành Kịch bản L2 Scenarios tinh gọn theo chuẩn Ponytail.
type: scenario
why: Tận dụng kho tri thức 293 skills của ECC mà không làm ô nhiễm Context và không gây phình to System Prompt.
how_to_apply: Áp dụng khi dự án phát sinh bài toán công nghệ chuyên biệt cần nạp thêm best practices.
---

# SOP: CHUYỂN HÓA SKILL JIT THÀNH KỊCH BẢN L2 SCENARIO
<!-- Governance: Bát Khóa An Toàn v3.8 | Level: L2 Scenario -->

## 1. NGUYÊN TẮC BẤT BIẾN: CẤM CÀI ĐẶT BỪA BÃI
* **Zero Global Pollution**: Tuyệt đối CẤM cài đặt gói `full` 293 skills vào hệ sinh thái agent.
* **Just-In-Time (JIT) Staging**: Chỉ trích xuất đúng 1 skill phục vụ trực tiếp cho lát cắt công việc hiện tại.
* **Ponytail Filtering**: Mọi skill sau khi chuyển hóa phải được cô đọng dưới 100 dòng, loại bỏ toàn bộ boilerplate thừa.

---

## 2. QUY TRÌNH 4 BƯỚC CHUYỂN HÓA

```mermaid
flowchart LR
    S1["1. Extract<br/>(Lấy đúng 1 Skill)"] --> S2["2. Strip Bloat<br/>(Lọc rác & Ponytail)"]
    S2 --> S3["3. Standardize<br/>(Thêm Frontmatter L2)"]
    S3 --> S4["4. Stage to L2<br/>(docs/memory/scenarios/)"]
    S4 --> S5["5. Sunset / Vault<br/>(Đóng gói về DEV_HUB)"]
```

### Bước 1: Trích Xuất Chọn Lọc (Extract)
* Xác định chính xác nhu cầu công nghệ (Ví dụ: Dự án SaaS cần tích hợp thanh toán Stripe $\rightarrow$ chọn skill `stripe-patterns`; cần tối ưu ClickHouse $\rightarrow$ chọn `clickhouse-io`).
* Dùng `read_url_content` hoặc công cụ GitHub MCP để đọc nội dung file `SKILL.md` từ kho ECC.

### Bước 2: Tinh Lọc & Cắt Gọt (Strip Bloat)
* Giữ lại:
  * Nguyên lý thiết kế cốt lõi (Core Principles).
  * Quy ước bất biến (Invariants / Constraints).
  * Các bẫy lỗi thường gặp (Common Gotchas & Edge Cases).
* Cắt bỏ:
  * Toàn bộ mã nguồn mẫu dài dòng (thay bằng pseudocode hoặc con trỏ tài liệu).
  * Các dependency thư viện bên ngoài không cần thiết.

### Bước 3: Chuẩn Hóa Frontmatter (Standardize)
Đóng gói kịch bản thành file Markdown đặt tại `docs/memory/scenarios/sop_<name>.md` với header chuẩn:
```yaml
---
name: sop_<name>
description: <Mô tả ngắn gọn về giải pháp>
type: scenario
why: <Lý do áp dụng và bài học thực tiễn>
how_to_apply: <Cách Agent sử dụng kịch bản này>
---
```

### Bước 4: Thu Hồi & Đóng Gói (Sunset to Vault)
* Sau khi lát cắt hoàn thành và tính năng đã ổn định:
* Nếu kịch bản không mang tính cốt lõi của dự án hiện tại: Di chuyển file vào phòng thí nghiệm hoặc kho giải pháp chung (`_DEV_HUB`) để giải phóng không gian bộ nhớ L2, bảo đảm context luôn thanh mảnh.
