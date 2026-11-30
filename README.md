# Hệ Thống Đăng Ký Tín Chỉ Và Hỗ Trợ Quản Lý Học Tập (ICTU)

Đồ án Tốt nghiệp ngành Công nghệ Thông tin — Trường Đại học Công nghệ Thông tin và Truyền thông (ICTU), Đại học Thái Nguyên.

- **Sinh viên thực hiện:** Phạm Công Phúc — MSV: `DTC235200592`
- **Công nghệ sử dụng:** Java 17, Spring Boot 3.4, Spring Security (JWT + BCrypt), PostgreSQL 16, ReactJS (Vite).

## 1. Tính năng nổi bật
- **Xác thực & Phân quyền RBAC 3 vai trò:** Sinh viên (`ROLE_STUDENT`), Giảng viên (`ROLE_LECTURER`), Phòng Đào tạo (`ROLE_ADMIN`). Mỗi giảng viên phụ trách 1 học phần riêng biệt và chỉ được nhập điểm cho sinh viên thuộc học phần đó.
- **Xử lý tranh chấp đồng thời (Concurrency Control):** Áp dụng khóa bi quan `@Lock(PESSIMISTIC_WRITE)` (`SELECT ... FOR UPDATE`) ngăn chặn vượt sĩ số khi nhiều sinh viên đăng ký cùng thời điểm.
- **Kiểm tra ràng buộc học vụ tự động:** Chống đăng ký trùng mã học phần, chống trùng khung tiết thời khóa biểu trong tuần, giới hạn tối đa **25 tín chỉ/học kỳ**.
- **Thời khóa biểu lưới tuần & Tính học phí tự động:** Ánh xạ lịch học Thứ 2 – Thứ 7 (Tiết 1 – 12) kèm khung giờ thực tế và tính học phí tự động (`450.000đ/tín chỉ`).
- **Quản lý điểm chuẩn quy chế ICTU:** Tính điểm tổng kết `5% CC + 15% LMS + 30% TH + 50% Thi`, xem trước kết quả quy đổi trực tiếp, tự động quy đổi điểm chữ và GPA hệ 4.
- **Trợ Lý Ảo AI Đa Vai Trò:** Gợi ý môn học không trùng lịch, tra cứu lịch học/phòng học, tính nháp điểm qua hội thoại, thống kê lớp phụ trách cho Giảng viên và báo cáo đào tạo – tài chính cho Phòng Đào tạo.

## 2. Hướng dẫn cài đặt & Chạy hệ thống
1. **Cơ sở dữ liệu (PostgreSQL 16):** Tạo database `course_registration_db` và nạp tệp `database/course_registration_db.sql`.
2. **Backend (Spring Boot):** Mở thư mục `course-registration-backend` bằng IntelliJ IDEA, cấu hình mật khẩu PostgreSQL trong `src/main/resources/application.properties` và chạy `CourseRegistrationBackendApplication` (cổng `8080`).
3. **Frontend (ReactJS):** Mở terminal tại `course-registration-frontend`, chạy `npm install` và `npm run dev` (truy cập `http://localhost:5173`).

## 3. Tài khoản kiểm thử (Mật khẩu mặc định: `123456`)
| Vai trò | Tên đăng nhập | Ghi chú |
| :--- | :--- | :--- |
| **Sinh viên** | `DTC235200592` | Đăng ký tín chỉ, xem TKB tuần, xem bảng điểm & GPA |
| **Giảng viên Môn 1** | `GV001` | Nhập điểm riêng học phần phụ trách |
| **Giảng viên Môn 2** | `GV002` | Nhập điểm riêng học phần phụ trách |
| **Phòng Đào tạo** | `admin` | Mở lớp học phần, xác nhận nộp học phí, khóa sổ điểm |
