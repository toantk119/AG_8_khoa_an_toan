---
name: sop_source_driven_development
description: Quy chuẩn Dẫn nguồn chuẩn phiên bản, neo mọi triển khai kỹ thuật vào tài liệu chính thức (Cite Official Docs & Version Anchoring).
tier: L2 Scenario
triggers:
  - Khi bắt đầu viết code sử dụng framework hoặc thư viện bên ngoài
  - Khi thư viện có sự thay đổi lớn giữa các phiên bản (major version jump)
  - Tự động chạy trong pha /build và /build auto
---

# SOP: Dẫn Nguồn Chuẩn Phiên Bản (Source-Driven Development)
<!-- Standards: source-driven-development (Addy Osmani) x Bát Khóa An Toàn v3.7 Khóa 5 & Khóa 8 -->

## 1. Mục Đích
Triệt tiêu hoàn toàn thói quen "code mò theo trí nhớ huấn luyện cũ" dẫn đến ảo giác (hallucination) về API đã deprecated hoặc không tồn tại. Mọi giải pháp framework phải có nguồn kiểm chứng rõ ràng.

## 2. Quy Trình 3 Bước Tự Động
```
1. PHÁT HIỆN VERSION ──▶ 2. TRA CỨU TINH GỌN (JIT) ──▶ 3. TRÍCH DẪN NGUỒN (CITE)
 (Đọc config trên đĩa)    (Trích xuất đúng cú pháp)      (Ghi link vào commit/report)
```

1. **Bước 1 — Phát hiện Version trên đĩa (Detect Stack & Version)**:
   - Đọc trực tiếp file quản lý dependency của dự án (`package.json`, `requirements.txt`, `Cargo.toml`, `go.mod`).
   - Xác định chính xác phiên bản chính (Major/Minor version) đang sử dụng. Cấm suy đoán.
2. **Bước 2 — Tra cứu Tinh gọn & Chống Treo (JIT Reading & Anti-Hang)**:
   - Chỉ đọc đúng phần tài liệu tương ứng với API/tính năng cần triển khai.
   - Tuyệt đối CẤM cào toàn bộ trang web hoặc dump raw HTML lớn vào context gây nghẽn luồng IPC.
3. **Bước 3 — Trích dẫn Nguồn Chính Thức (Cite Sources)**:
   - Bắt buộc đính kèm link tài liệu chính thức (Official Doc URL) vào báo cáo tiến độ hoặc commit message.

## 3. Miễn Trừ
- Logic thuật toán thuần túy (loops, conditionals, math).
- Thư viện tiêu chuẩn (Python Standard Library, Native JS/Browser API).
