---
name: sop_feedback_engine
description: Quy trình thu nạp, sàng lọc và chuyển hóa phản hồi (Feedback-to-Code) cho Bát Khóa An Toàn v3.8.
type: scenario
why: Biến phản hồi của Owner và Khách hàng SaaS thành nguồn sự thật tối cao (Ground Truth) để cải tiến sản phẩm mà không làm phá vỡ kỷ luật lát cắt.
how_to_apply: Áp dụng khi tiếp nhận góp ý, phàn nàn, báo lỗi hoặc yêu cầu tính năng từ Owner hoặc Khách hàng.
---

# SOP: CƠ CHẾ THU NẠP & CHUYỂN HÓA PHẢN HỒI (FEEDBACK-TO-CODE ENGINE)
<!-- Governance: Bát Khóa An Toàn v3.8 | Level: L2 Scenario -->

## 1. NGUYÊN TẮC BẤT BIẾN (INVARIANTS)
* **Feedback Là Nguồn Sự Thật Tối Cao (Ground Truth)**: Phản hồi thực tế từ người dùng có giá trị kiểm chứng cao hơn mọi giả định phòng thí nghiệm.
* **Bảo Vệ Ranh Giới Lát Cắt (No Scope Creep)**: Tuyệt đối CẤM tự ý nhét yêu cầu tính năng mới vào lát cắt đang thi công. Mọi ý tưởng mới phải qua bước sàng lọc vào Backlog.
* **Cơ Chế Ghi Vết L0 Append-Only**: Mọi phản hồi đều phải được lưu trữ bất biến tại `docs/traces/feedback_ledger.jsonl`.

---

## 2. QUY TRÌNH 3 BƯỚC THU NẠP & CHUYỂN HÓA

```mermaid
flowchart TD
    subgraph Step1["BƯỚC 1: THU NẠP (INGEST)"]
        I1["Nhận phản hồi từ Owner / Khách hàng SaaS"] --> I2["Chạy tools/hooks/feedback_recorder.py"]
        I2 --> I3["Append vào docs/traces/feedback_ledger.jsonl"]
    end

    subgraph Step2["BƯỚC 2: SÀNG LỌC (TRIAGE)"]
        I3 --> T{"Phân loại 3 Nhóm"}
        T -->|Nhóm 1: Bug Thực Tế| C1["Critical Bug / Data Leak"]
        T -->|Nhóm 2: Điểm Nghẽn UX| C2["UX Friction / Confusion"]
        T -->|Nhóm 3: Ý Tưởng Mới| C3["Feature Request / Wishlist"]
    end

    subgraph Step3["BƯỚC 3: CHUYỂN HÓA (DISPATCH)"]
        C1 -->|Fast-track Tier 1| D1["Viết ngay bài test Prove-It (RED)<br/>Sửa code tối thiểu sang GREEN"]
        C2 -->|Tier 2 Spec| D2["Kích hoạt /spec cho Lát cắt mới<br/>Tối giản theo Ponytail"]
        C3 -->|Cách ly| D3["Xếp vào Backlog dự án<br/>Bảo vệ Single Slice của lát cắt hiện tại"]
    end
```

### Bước 1: Thu Nạp (Ingest)
* Khi Owner nhắc nhở hoặc khách hàng SaaS gửi feedback:
* Agent hoặc Owner kích hoạt lệnh ghi nhanh:
  ```bash
  python tools/hooks/feedback_recorder.py \
    --source OWNER \
    --category GOVERNANCE \
    --severity HIGH \
    --content "Nội dung phản hồi" \
    --action-ref "Mã lát cắt hoặc commit liên quan"
  ```

### Bước 2: Sàng Lọc (Triage)
* **Nhóm 1 - Bug Thực Tế**: Lỗi làm hỏng luồng nghiệp vụ, rò rỉ dữ liệu multi-tenant, hoặc crash runtime. Gán `severity: CRITICAL` hoặc `HIGH`.
* **Nhóm 2 - Điểm Nghẽn UX**: Khách hàng thao tác khó khăn, khó hiểu, hoặc giao diện gây nhầm lẫn. Gán `severity: MEDIUM`.
* **Nhóm 3 - Ý Tưởng Tính Năng**: Đề xuất chức năng mới. Gán `severity: LOW`.

### Bước 3: Chuyển Hóa (Dispatch)
* **Với Nhóm 1 (Bug)**: Lập tức mở lát cắt sửa lỗi Tier 1, áp dụng nghiêm ngặt **Prove-It Pattern** (chạy test FAIL trước khi fix code).
* **Với Nhóm 2 (UX)**: Đưa vào backlog ưu tiên cao để mở lát cắt kế tiếp, kết hợp skill `/impeccable` để thanh lọc UI/UX.
* **Với Nhóm 3 (Wishlist)**: Đưa vào danh sách chờ trong `PROJECT_STATE.md`. Giữ nguyên hiện trạng lát cắt đang thi công.
