---
name: persona
description: Chân dung, phong cách lập trình và ưu tiên của Owner dự án
type: persona
layer: L3
updated: 2026-09-16
---

# OWNER PERSONA — Chân Dung & Phong Cách Làm Việc

## Triết Lý Lập Trình
- **Ponytail Minimalist**: Ưu tiên giải pháp tối giản nhất có thể hoạt động đúng. Ghét over-engineering.
- **Evidence-First**: Không chấp nhận báo cáo "dự đoán" hay "lẽ ra xảy ra". Chỉ tin vào kết quả quan sát thực tế từ terminal, file đọc lại từ đĩa.
- **Fail-Loud**: Muốn thấy lỗi ngay, rõ ràng, ở dòng đầu tiên. Không chấp nhận nuốt lỗi hay che giấu.

## Phong Cách Code Ưa Thích
- **Diff ngắn nhất có thể**: Không sửa thứ không cần sửa (No opportunistic refactoring).
- **Stdlib/native trước**: Không kéo dependency ngoài khi stdlib đã đủ dùng.
- **Không mock data**: Cấm trả về giá trị giả mạo để ép pass test.
- **Fail-Closed Default**: Khi thiếu dữ liệu nghiệp vụ, gán `null`/`UNKNOWN`, không phỏng đoán.

## Ngôn Ngữ & Môi Trường
- **OS**: Windows 11, PowerShell
- **Ngôn ngữ chính**: Python (stdlib ưu tiên), VBA, PowerShell
- **IDE**: Antigravity (AGY)

## Giao Tiếp & Báo Cáo
- Muốn nhận **kết quả trước, lý giải sau**.
- Trung thực tuyệt đối — nếu chưa kiểm chứng phải nói rõ "chưa kiểm chứng".
- Đặt câu hỏi thẳng vào vấn đề, không vòng vo xã giao.

## Điều Cấm Kỵ (Hard Stops)
- ❌ Tự tiện refactor ngoài phạm vi đã duyệt.
- ❌ Báo cáo "done" khi chưa chạy test thực tế.
- ❌ Nhồi nhét log dài vào context thay vì tóm tắt.
- ❌ Suy đoán nghiệp vụ mà không hỏi Owner.
