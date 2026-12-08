# ĐẶC TẢ NGHIỆP VỤ: NÂNG CẤP BÁT KHÓA AN TOÀN v3.9.3 — LEAN GOVERNANCE & STRICT RUNTIME ENFORCEMENT
<!-- Standards: Spec-Driven Development x Bát Khóa An Toàn v3.9.2 & Ponytail Minimalism -->

## 1. Mục Tiêu & Bối Cảnh (Objective & Why)
- **Người dùng mục tiêu**: Owner (làm việc trực tiếp 1-1 cùng AI hàng ngày trên môi trường phát triển, đồng thời điều phối các tác nhân dòng lệnh bên ngoài cho các lát cắt độc lập).
- **Vấn đề cần giải quyết**:
  1. *Trùng lặp nguồn quy tắc gây hao hụt ngữ cảnh*: Toàn văn bộ quy tắc 8 Khóa đang bị nạp lặp lại ở cả tầng quản trị toàn cục lẫn tầng hồ sơ dự án (kèm độ lệch chi tiết giữa các phiên bản), làm tiêu tốn ngân sách ngữ cảnh ngay từ lượt đầu tiên.
  2. *Ma sát quy trình điều phối ở tác vụ thường ngày*: Quy trình điều phối đa tác nhân (thăm dò độ trễ mạng, hỏi chọn tác nhân, vòng lặp 3 vai trò) đang gắn chung vào luồng mặc định, gây cồng kềnh khi xử lý các tác vụ nhỏ 1-1.
  3. *Nặng thủ tục trạng thái phụ*: Việc sinh nhiều bản ghi trạng thái phụ cho mọi thay đổi nhỏ làm phân tán sự tập trung khỏi 3 chốt bảo vệ cốt lõi (khóa cứng phạm vi trước khi sửa, kiểm chứng bằng phép thử thực tế, báo cáo theo bằng chứng).
  4. *Khoảng hở cưỡng chế ở tầng thực thi (Runtime)*: Cổng kiểm soát tự động trước thao tác công cụ hiện đang tắt và chưa khớp danh mục hành động thực tế, khiến kỷ luật cách ly hoạch định và khóa phạm vi vẫn phụ thuộc vào khả năng ghi nhớ của mô hình AI.
- **Giá trị mang lại**: Thiết lập phiên bản **v3.9.3** vừa tinh gọn ngữ cảnh đầu phiên và quy trình tương tác 1-1, vừa đóng kín rào chắn vật lý ở tầng thực thi để ngăn chặn hành vi sửa code khi chưa chốt phạm vi hoặc sửa lan ngoài phạm vi cho phép.

---

## 2. Tiêu Chí Nghiệm Thu Định Lượng (Quantitative Acceptance Criteria)
- [ ] `AC-01 (Một Nguồn Quy Chuẩn Đầy Đủ & Hồ Sơ Dự Án Tinh Gọn — Phương án 2B)`: Toàn văn chi tiết 8 Khóa chỉ duy trì tại một nguồn quản trị toàn cục duy nhất; bản chỉ dẫn tại cấp dự án giới hạn ở $\le 50$ dòng, chỉ gồm 5–8 dòng tóm tắt các chốt kỷ luật cốt lõi (để công cụ độc lập bên ngoài vẫn nắm được nguyên tắc nền tảng) cùng thông tin đặc thù của riêng dự án đó, giúp giảm tối thiểu $50\%$ dung lượng văn bản quy tắc nạp trùng ở đầu phiên.
- [ ] `AC-02 (Phân Luồng Chế Độ Vận Hành Kép — Dual-Mode)`: Hệ thống phân định rõ hai chế độ:
  - *Chế độ Tương tác Tinh gọn (Mặc định cho làm việc 1-1)*: Bỏ qua bước thăm dò độ trễ mạng, hộp thoại chọn tác nhân và vòng lặp nhiều tác nhân; vận hành gọn theo chu trình *Chốt danh sách phạm vi $\rightarrow$ Thực thi $\rightarrow$ Kiểm thử một chạm $\rightarrow$ Báo cáo bằng chứng*.
  - *Chế độ Điều phối Đa tác nhân (Kích hoạt có điều kiện)*: Chỉ bật quy trình thăm dò độ trễ, lựa chọn tác nhân, đóng gói giao việc cho tác nhân ngoài và thẩm định chéo khi Owner gọi lệnh tự hành/nhóm hoặc khi lát cắt thuộc diện phân rã nhiều module.
- [ ] `AC-03 (Giảm Thủ Tục Phụ Ở Lát Cắt Nhỏ, Giữ Vững 3 Chốt Lõi)`: Với lát cắt hạng nhẹ ($< 50$ dòng biến động), hệ thống lược bỏ các bước ghi chép trạng thái trung gian không phục vụ cưỡng chế, chỉ giữ đúng 3 điều kiện bắt buộc: (1) Đã khai báo danh sách phạm vi cho phép trước khi sửa, (2) Chạy kiểm thử thực tế đạt PASS (kèm bước tái hiện lỗi FAIL trước khi sửa đối với bugfix), (3) Đối chiếu biến động thực tế khớp danh sách phạm vi đã khai báo.
- [ ] `AC-04 (Khóa Cứng Phạm Vi Không Ngoại Lệ Tại Tầng Thực Thi — Phương án 1B)`: Cổng kiểm soát tầng thực thi hoạt động theo nguyên tắc phòng vệ đóng (Fail-Closed):
  - Khi đang ở trạng thái cách ly hoạch định (lập đặc tả hoặc lập kế hoạch): tự động chặn (`deny`) các hành động ghi/sửa tài nguyên dự án và các lệnh biến đổi trạng thái dự án (chỉ cho phép xuất tài liệu hoạch định).
  - Khi ở ngoài pha hoạch định: mọi thao tác ghi/sửa vào tài nguyên dự án **bắt buộc phải khớp với danh sách phạm vi cho phép đang hiệu lực**; nếu chưa có danh sách phạm vi, hoặc đích tác động nằm ngoài danh sách, hoặc chạm vùng hệ thống nhạy cảm thì cổng thực thi tự động chặn (`deny`) ngay lập tức (không cho phép sửa nóng tự do).
- [ ] `AC-05 (Phản Hồi Nhanh & Thông Báo Chặn Tường Minh)`: Mỗi lần kiểm tra tại cổng thực thi hoàn tất trong $\le 2$ giây; khi từ chối thao tác phải trả về lý do rõ ràng (ví dụ: đang trong trạng thái cách ly hoạch định, chưa khởi tạo danh sách phạm vi, hoặc mục tiêu nằm ngoài danh sách cho phép) để AI và Owner nhận biết ngay.

---

## 3. Rào Chắn Ranh Giới (Boundaries & Scope Fencing)
- **Bắt buộc có (Always Do)**:
  - Áp dụng kỷ luật khóa phạm vi ở tầng thực thi cho mọi thay đổi lên dự án: muốn sửa dự án phải chốt danh sách phạm vi trước.
  - Duy trì kiểm thử một chạm và báo cáo trung thực dựa trên đầu ra thực tế (nêu lỗi ở đầu phản hồi, dùng ngôn từ thực tế, không phóng đại).
  - Bảo toàn tính tương thích với hạ tầng bộ nhớ phân tầng và các quy ước dữ liệu/bảo mật hiện hữu.
  - Chỉ gỡ trạng thái cách ly hoạch định và cấp hiệu lực cho danh sách phạm vi khi có xác nhận duyệt trực tiếp từ Owner.
- **Phải hỏi ý kiến trước (Ask First)**:
  - Trước khi mở rộng thêm mục tiêu mới vào danh sách phạm vi cho phép khi đang thi công dở lát cắt.
  - Trước khi kích hoạt Chế độ Điều phối Đa tác nhân gọi tác nhân bên ngoài.
- **Ranh giới KHÔNG LÀM (Out-of-Scope / Never Do)**:
  - Không cho phép sửa nóng dự án khi chưa khai báo danh sách phạm vi hợp lệ.
  - Không xây dựng trình chạy nền mới, không kéo thêm thư viện ngoài hay dựng cơ sở dữ liệu phụ.
  - Không làm tăng tổng dung lượng văn bản quy tắc so với phiên bản `v3.9.2`.

---

## 4. Lăng Kính Nghịch Đảo & Mầm Mống Đột Phá (Reverse Lens & Breakthrough Seeds)
- **Tối giản Thao tác (Invert the Action)**: Thay vì phải duy trì nhiều loại cờ thủ tục rời rạc cho chế độ làm việc thường ngày, **chính sự hiện diện của Danh sách Phạm vi Đã Duyệt** đóng vai trò là chiếc chìa khóa duy nhất mở cổng thực thi: chưa có danh sách (hoặc đang hoạch định) thì cổng khóa, có danh sách được duyệt thì cổng chỉ mở đúng những cánh cửa có tên trong danh sách, xong lát cắt thu hồi chìa khóa là cổng tự khóa lại.
- **Điểm Thống nhất Tiềm ẩn (Hidden Unity)**: Cách ly hoạch định và kiểm soát phạm vi thi công thực chất là hai trạng thái của cùng một bài toán **Kiểm soát Quyền Ghi theo Danh sách Cấp phép**: ở pha hoạch định, danh sách cấp phép chỉ chứa tài liệu hoạch định; ở pha thi công, danh sách cấp phép chỉ chứa các mục tiêu mà Owner đã duyệt.
- **Mầm mống Đột phá cho Plan (Breakthrough Seed)**: Hợp nhất cơ chế gác cổng trước thao tác dựa trên một cấu trúc trạng thái phạm vi tối giản và tái sử dụng cổng kiểm duyệt sẵn có của hạ tầng quản trị; đồng thời cô đọng bản chỉ dẫn cấp dự án thành khung $\le 50$ dòng dùng chung được cho cả môi trường phát triển chính lẫn công cụ dòng lệnh ngoài.

---

## 5. Hợp Đồng Dữ Liệu Nghiệp Vụ (Business Data Contract)
*(Mô tả bản chất dữ liệu logic của cơ chế quản trị v3.9.3)*
- **Các trường dữ liệu bắt buộc**:
  - `governance_version`: Định danh phiên bản quy chuẩn (`3.9.3`).
  - `execution_mode`: Chế độ vận hành, nhận giá trị `INTERACTIVE_LEAN` (mặc định) hoặc `MULTI_AGENT_OAEP`.
  - `quarantine_state`: Trạng thái cách ly hoạch định, nhận giá trị `ACTIVE` hoặc `INACTIVE`.
  - `active_allowlist`: Tập hợp các đích tài nguyên dự án được Owner phê duyệt cho phép biến đổi trong lát cắt hiện tại (có thể rỗng/`null` khi chưa duyệt phạm vi).
  - `slice_tier`: Phân hạng lát cắt, nhận giá trị `TIER_1_FAST` ($< 50$ dòng biến động) hoặc `TIER_2_GOVERNED`.
  - `guard_decision`: Kết quả thẩm định từ cổng thực thi gồm quyết định (`allow` hoặc `deny`) và lý do cụ thể (`reason`).
- **Quy tắc kiểm thực (Validation rules)**:
  - Khi `quarantine_state = ACTIVE`: mọi thao tác biến đổi ngoài tài liệu hoạch định nhận `guard_decision = deny`.
  - Khi `quarantine_state = INACTIVE`: nếu `active_allowlist` rỗng/`null` hoặc đích tác động không khớp phần tử nào trong `active_allowlist` (hoặc thuộc vùng hệ thống nhạy cảm), thao tác biến đổi nhận `guard_decision = deny`.
  - Việc chuyển `quarantine_state` sang `INACTIVE` và ghi nhận `active_allowlist` chỉ thực hiện sau khi có phản hồi duyệt trực tiếp từ Owner.
- **Giá trị mặc định khi thiếu**:
  - Trường nghiệp vụ chưa xác định gán `UNKNOWN` hoặc `null`.
  - Mặc định `execution_mode = INTERACTIVE_LEAN`, `active_allowlist = null` (tương đương khóa ghi dự án theo nguyên tắc Fail-Closed cho tới khi phạm vi được duyệt).

---

## 6. Quyết Định Thiết Kế Đã Chốt (Resolved Decisions)
> [!IMPORTANT]
> **Owner đã xác nhận chốt 2 quyết định kiến trúc nghiệp vụ cho v3.9.3**:
> 1. **Phương án 1B (Strict Fail-Closed Allowlist Guard)**: Khóa cứng phạm vi không ngoại lệ ở tầng thực thi — ngoài việc chặn trong pha hoạch định, mọi thao tác sửa dự án thường ngày đều bắt buộc phải nằm trong danh sách phạm vi cho phép (`active_allowlist`) đang hiệu lực; không cho phép sửa nóng tự do khi chưa chốt phạm vi.
> 2. **Phương án 2B (Single Global Source + Compact Project Summary)**: Toàn văn 8 Khóa đặt tại nguồn quản trị toàn cục; bản chỉ dẫn tại cấp dự án giới hạn $\le 50$ dòng gồm đặc thù riêng của dự án kèm bản tóm tắt ngắn các chốt kỷ luật bất biến để vẫn tương thích khi gọi các tác nhân dòng lệnh độc lập bên ngoài.
