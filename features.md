# Product Name (Concept): Reminders - Shared Widget Reminders
**Tagline:** Don't just remind yourself, remind the ones you love.

## 1. Tổng quan sản phẩm (Product Overview)
Một ứng dụng di động tập trung vào **Widget (Tiện ích)**, cho phép người dùng gửi các lời nhắc (Reminders) trực tiếp lên màn hình chính (Home Screen) của bạn bè/người yêu. Thay vì gửi tin nhắn, lời nhắc sẽ xuất hiện như một tờ giấy nhớ "bắt mắt" mà người nhận không thể lờ đi.

* **Core Loop:** Người A tạo Reminder -> Widget của Người B hiện Reminder -> Người B xác nhận và chụp ảnh nếu có (Photo Proof) -> Widget của Người A hiện xác nhận -> Hoàn thành.
* **Vibe:** Thân mật, vui vẻ, cá nhân hóa (tương tự Locket Widget).

---

## 2. Tính năng chính (Key Features)

### 2.1. The Smart Widget (Multi-User Logic)
Vì ứng dụng hỗ trợ mô hình **N-N** (Một người có thể kết nối với nhiều bạn bè), Widget sẽ không hoạt động tĩnh mà hoạt động theo cơ chế **Priority Stack (Hàng đợi ưu tiên)**. Widget sẽ tự động quyết định nội dung quan trọng nhất để hiển thị tại thời điểm hiện tại.

#### A. Các trạng thái hiển thị (Widget States)

**1. Trạng thái Feedback (Kết quả - Priority: High)**
* **Điều kiện:** Khi người mà bạn đã nhắc nhở hoàn thành nhiệm vụ và gửi "Photo Proof".
* **Cơ chế "Takeover":** Trạng thái này sẽ **chiếm quyền hiển thị** của Widget trong một khoảng thời gian ngắn (VD: 30 phút/task) hoặc cho đến khi bạn tương tác.
* **Xử lý trùng lặp:** Nếu có nhiều người gửi Proof cùng lúc, Widget sẽ tự động **xoay vòng (cycle)** hiển thị từng ảnh sau mỗi 15-30 giây, hoặc hiển thị ảnh mới nhất.
* **Hiển thị:**
    * Ảnh "Photo Proof" full widget.
    * Avatar người gửi + Badge "Done".
    * Nút thả tim nhanh.

**2. Trạng thái Active (Có Task cần làm - Priority: Medium)**
* **Điều kiện:** Khi bạn nhận được Reminder từ người khác.
* **Cơ chế "Stacked Queue" (Hàng đợi chồng):**
    * *Single Task:* Hiển thị chi tiết nội dung task đó.
    * *Multiple Tasks:* Hiển thị task có độ ưu tiên cao nhất (gần hết hạn hoặc mới nhất) lên trên cùng.
* **Hiển thị:**
    * Nội dung: "Uống nước đi!", "Về nhà chưa?".
    * Nền: Màu nổi bật (Vàng/Cam/Đỏ tùy mức độ khẩn cấp).
    * **Counter Badge:** Nếu có nhiều task đang chờ, hiển thị số lượng nhỏ ở góc (VD: `+3 tasks` hoặc icon avatar nhỏ của những người gửi khác).

**3. Trạng thái Idle (Rảnh rỗi - Priority: Low)**
* **Điều kiện:** Khi bạn đã hoàn thành hết các task được giao và chưa có ai gửi kết quả mới (Feedback) cho bạn.
* **Mục tiêu:** Kêu gọi hành động (Call to Action) để duy trì tương tác.
* **Hiển thị:**
    * Nút to rõ: **"Remind Someone"** (Nhắc nhở ai đó đi).
    * Hoặc: List Avatar nhanh của Top Friends để bấm vào gửi task ngay.
    * Câu quote vui vẻ: *"All clear! You are a good noodle."*

#### B. Logic ưu tiên hiển thị (Priority Logic for Dev)
Để tránh xung đột khi vừa nhận task, vừa nhận ảnh kết quả, hệ thống tuân theo thứ tự ưu tiên hiển thị (Z-Index) như sau:

1.  **Mức 1 (Cao nhất): New Photo Proof** (Niềm vui/Kết quả cần được ưu tiên nhìn thấy ngay).
2.  **Mức 2: Urgent Task** (Task đã bị "Buzz" hoặc quá hạn/sắp hết hạn).
3.  **Mức 3: New Task** (Task mới nhận).
4.  **Mức 4 (Thấp nhất): Idle State**.

> **UX Note:** Khi người dùng bấm vào Widget ở trạng thái "Active (Stacked)", ứng dụng sẽ mở ra danh sách dạng **Card Swiping** (Vuốt trái/phải - kiểu Tinder) để xem và thực hiện lần lượt các task từ những người bạn khác nhau.

### 2.2. Gửi Reminder (Sender Flow)
* **Quick Compose (Soạn nhanh):** Giao diện tối giản, tập trung vào nội dung và hình ảnh.
* **Templates (Mẫu có sẵn):** Các icon/text nhanh cho các việc lặp lại thường xuyên: *Uống thuốc, Ăn trưa, Ngủ sớm, Đón em, Gọi cho mẹ.*
* **Tùy biến Visual (Customization):**
    * Chọn Font chữ (viết tay, bold, cute).
    * Chọn màu nền Sticker/Note.
    * Thêm Emoji/Sticker động vào lời nhắc để tăng tính biểu cảm.
* **Cài đặt Thời gian (Time Settings) - *Quan trọng*:**
    * **Hẹn giờ gửi (Schedule Send):** Tùy chọn gửi ngay lập tức (Send Now) hoặc hẹn giờ xuất hiện (VD: Soạn từ tối nay nhưng 7:00 sáng mai mới hiện trên máy người kia).
    * **Đặt Deadline (Hạn chót):** Thiết lập thời gian phải hoàn thành task.
        * *Quick Options:* "Trong 30 phút", "Trong 1 giờ", "Trước 12h trưa", "Hết ngày hôm nay".
        * *Logic:* Hệ thống sẽ dựa vào mốc Deadline này để:
            1. Gửi thông báo nhắc nhở (Remind Notification) khi sắp hết giờ.
            2. Chuyển Widget sang màu đỏ (Urgent Mode).

### 2.3. Xác nhận bằng hình ảnh (Photo Proof)
Cơ chế xác thực "Trust but Verify" (Tin nhưng cần kiểm chứng).
* **Camera Only:** Người nhận không thể upload ảnh từ thư viện (Gallery) để tránh gian lận. Phải chụp ảnh thực tế ngay lúc đó (Real-time Camera).
* **Flow:** Bấm Widget -> Camera mở lên -> Chụp bằng chứng (VD: Chụp ly nước đã uống hết) -> Bấm Gửi -> Task chuyển sang trạng thái "Done".

### 2.4. Tương tác & "Chọc ghẹo" (Interactions)
* **Nudge/Buzz (Chọc):** Nếu quá thời gian mà người nhận chưa làm (chưa có Photo Proof), người gửi có thể bấm nút "Buzz".
    * *Hệ quả:* Điện thoại người nhận rung mạnh, hoặc gửi thông báo Push Notification với âm thanh lớn/vui nhộn. Widget chuyển màu đỏ (Urgent).
* **Reactions:** Sau khi nhận được "Photo Proof", người gửi có thể thả tim/haha/thương thương lên tấm ảnh đó.

### 2.5. Lịch sử & Chuỗi (History & Streaks)
* **History Feed:** Xem lại dòng thời gian các nhắc nhở đã hoàn thành (dạng cuộn dọc giống Locket/TikTok).
* **Streak Count:** Đếm số ngày liên tục hai người hoàn thành nhiệm vụ cho nhau.
    * *Phần thưởng:* Mở khóa Skin mới cho Widget hoặc Badge đặc biệt nếu giữ Streak 7 ngày, 30 ngày.

### 2.6. Quản lý Task & Thời hạn (Task Logic & Deadlines)

#### A. Deadline & Đếm ngược (Countdown)
Mọi task được gửi đi đều gắn liền với yếu tố thời gian để tạo tính thúc giục.
* **Cơ chế Deadline:**
    * Khi tạo task, người gửi **bắt buộc** hoặc có tùy chọn set giờ hết hạn (VD: "Trong 30 phút", "Trước 10h tối", "Hết ngày hôm nay").
    * Nếu không set giờ cụ thể, mặc định là hết ngày (23:59).
* **Hiển thị trên Widget:**
    * *Bình thường:* Hiển thị giờ deadline nhỏ ở góc.
    * *Sắp hết hạn (Urgent Mode):* Khi còn < 30 phút (hoặc tùy cấu hình), Widget chuyển màu (VD: Cam/Đỏ) và hiển thị đồng hồ đếm ngược.
* **Thông báo nhắc nhở (Smart Notifications):**
    * App tự động gửi Push Notification cho người nhận khi sắp đến hạn: *"Sắp hết giờ rồi! Còn 15 phút để uống thuốc."*

#### B. Từ chối Task (Dismiss/Reject Flow)
Để tránh spam hoặc các task không phù hợp, người nhận có quyền từ chối thực hiện.
* **Thao tác:** Trong giao diện danh sách Task (Card Swiping), người dùng có thể **vuốt xuống (Swipe Down)** hoặc bấm nút `X` để bỏ qua task.
* **Lý do (Optional):** Có thể chọn nhanh lý do: *"Đang bận", "Đã làm rồi", "Không làm đâu"*.
* **Hệ quả:**
    * Task biến mất khỏi Widget của người nhận.
    * Người gửi nhận được thông báo: *"B đã từ chối task: [Tên task]"* (kèm icon buồn hoặc vỡ tim để giữ vibe vui vẻ).
    * **Penalty (Phạt - Optional):** Việc từ chối task có thể làm mất chuỗi Streak (để khuyến khích mọi người cam kết làm task).

---

## 3. Thiết kế & UX (Design Guidelines)

* **Style:** Gen Z, Aesthetic, Rounded corners (Bo tròn), Màu sắc Pastel hoặc Neon nổi bật.
* **User Onboarding:**
    * Hướng dẫn cực kỹ phần **Add Widget** (Vì thêm Widget trên iOS/Android là rào cản lớn nhất với người dùng không rành công nghệ).
    * Sync Contacts (Đồng bộ danh bạ) để tìm bạn bè nhanh.

---

## 4. Yêu cầu kỹ thuật (Technical High-level)

### Mobile App (Client)
* **Framework:** Flutter hoặc React Native (Tiết kiệm chi phí dev cho cả iOS/Android).
* **Native Modules:** Cần code native (Swift/Kotlin) để xử lý **Home Screen Widget** (vì Widget không chạy hoàn toàn trên code cross-platform).
* **Camera:** Custom Camera interface (không dùng camera mặc định của máy để kiểm soát UI).

### Backend (Server)
* **Infrastructure:** Google Firebase.
* **Database:** Firestore (NoSQL) - Tối ưu cho dữ liệu thời gian thực (Real-time).
* **Storage:** Firebase Storage - Lưu trữ ảnh "Photo Proof" (Có cơ chế tự xóa sau 30 ngày để tiết kiệm chi phí).
* **Auth:** Firebase Auth (Login bằng số điện thoại - OTP).
* **Notifications:** FCM (Firebase Cloud Messaging) - Xử lý Push Notification và trigger update Widget.

---

## 5. Monetization (Hướng kiếm tiền - Optional)
* **Freemium Model:** Miễn phí các tính năng cơ bản.
* **Premium (Gold):**
    * Gửi Reminder video (thay vì chỉ text).
    * Lưu lịch sử ảnh vĩnh viễn (Cloud storage).
    * Mở khóa các Theme Widget độc quyền (Halloween, Christmas, Love...).