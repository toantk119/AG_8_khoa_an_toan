---
name: sop_tiered_sunset
description: Quy trình Hoàng hôn phân tầng bảo toàn hợp đồng khi khai tử hoặc thay thế mã nguồn cũ (Tiered Deprecation & Migration).
tier: L2 Scenario
triggers:
  - Khi refactor, thay thế hoặc xóa bỏ hàm/module cũ
  - Khi dọn dẹp các thư viện dùng chung trong kho tri thức (_DEV_HUB)
  - Tự động chạy trong pha /review và quản trị mã nguồn
---

# SOP: Hoàng Hôn Phân Tầng (Tiered Deprecation & Sunset Protocol)
<!-- Standards: deprecation-and-migration (Addy Osmani) x Bát Khóa An Toàn v3.7 Khóa 7 & Khóa 8 -->

## 1. Mục Đích
Ngăn chặn hiện tượng âm thầm xóa code hoặc đổi API làm gãy các ứng dụng phụ thuộc (Broken Contracts), đồng thời bảo vệ triết lý Ponytail không bị biến tướng thành quy trình rườm rà đối với các dự án nhỏ.

## 2. Quy Tắc Phân Tầng Ranh Giới (Tiering Rule)

```
┌───────────────────────────────────────┐     ┌───────────────────────────────────────┐
│     TIER 1: CODE NỘI BỘ DỰ ÁN         │     │     TIER 2: KHO DÙNG CHUNG (_DEV_HUB) │
│           (Internal Scope)            │     │         (Shared / Public API)         │
├───────────────────────────────────────┤     ├───────────────────────────────────────┤
│ • Áp dụng triết lý Ponytail tối giản  │     │ • BẮT BUỘC quy trình Sunset 4 bước    │
│ • Xóa trực tiếp code chết             │     │ • Cấm xóa đột ngột gây gãy hệ thống   │
│ • Cập nhật call-sites + Test ./init   │     │ • Duy trì tính tương thích ngược      │
└───────────────────────────────────────┘     └───────────────────────────────────────┘
```

## 3. Quy Trình 4 Bước Cho Kho Dùng Chung (Shared Tier 2)
1. **Bước 1 — Cảnh Báo (Warn)**: Thêm thông điệp cảnh báo runtime khi hàm cũ được gọi (`console.warn` hoặc `warnings.warn`).
2. **Bước 2 — Đánh Dấu Tương Thích (Soft Deprecate)**:
   - Gắn decorator/tag `@deprecated` vào docstring.
   - Nêu rõ hàm thay thế mới cần sử dụng (Migration target).
3. **Bước 3 — Chặn Cứng (Hard Deprecate)**: Ném Exception/Error nếu mã nguồn cũ vẫn còn được gọi sau thời gian chuyển đổi quy định.
4. **Bước 4 — Bia Mộ (Tombstone)**: Xóa hoàn toàn phần thân hàm, chỉ giữ lại một dòng lỗi bia mộ chỉ dẫn cách cập nhật.
