---
name: sop_quantified_interview
description: Kịch bản Thẩm vấn lượng hóa bóc tách ý đồ thực sự của Owner trước khi lập spec hoặc code (Confidence Scoring & Single-Question Interrogation).
tier: L2 Scenario
triggers:
  - Khi yêu cầu mới còn mơ hồ, thiếu ranh giới hoặc có nhiều cách hiểu
  - Khi chỉ số tự tin của Agent về ý đồ của Owner < 85%
  - Tự động chạy trong pha /spec
---

# SOP: Thẩm Vấn Lượng Hóa (Quantified Interview Protocol)
<!-- Standards: interview-me (Addy Osmani) x Bát Khóa An Toàn v3.7 Khóa 8 -->

## 1. Mục Đích
Khai thác chính xác điều Owner **thực sự cần** thay vì điều Owner nghĩ là nên yêu cầu theo thói quen (True Intent vs. Stated Ask), hạn chế chi phí đập đi xây lại khi spec đã chốt.

## 2. Quy Tắc Bất Biến
1. **Một câu hỏi mỗi lượt (One-Question-At-A-Time)**: Tuyệt đối không tung danh sách dài 5-10 câu hỏi làm ngợp Owner. Chỉ hỏi duy nhất 1 câu cốt lõi nhất tại mỗi turn.
2. **Kèm Giả Thuyết & Điểm Tự Tin (Hypothesis & Confidence)**: Luôn nêu rõ suy đoán hiện tại của Agent và mức độ tự tin (0-100%) kèm lý do thiếu thông tin.
3. **Trần Câu Hỏi Cứng (Hard Cap $\le 3$ questions)**: Tuyệt đối không hỏi quá 3 câu liên tiếp trong một phiên làm rõ để tránh phình Context và làm loãng hội thoại.
4. **Ngưỡng Thoát Tự Động (Stop Condition)**: Khi độ tự tin đạt $\ge 85\%$, lập tức dừng phỏng vấn và xuất thẳng bản thảo `spec.md`.

## 3. Khuôn Mẫu Thực Hiện
Trước khi hỏi, Agent ghi nhận:
```markdown
HYPOTHESIS: [Ý hiểu tốt nhất của Agent trong 1 câu]
CONFIDENCE: ~[X]% — Thiếu: [Điểm còn mù mờ: Đối tượng / Ràng buộc / Tiêu chuẩn thành công]

👉 Câu hỏi làm rõ: [Đúng 1 câu hỏi trọng tâm nhất cần Owner xác nhận]
```
