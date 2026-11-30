package vn.edu.ictu.courseregistrationbackend.service;

import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import vn.edu.ictu.courseregistrationbackend.entity.*;
import vn.edu.ictu.courseregistrationbackend.repository.*;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.ArrayList;
import java.util.List;
import java.util.Set;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class ChatbotService {

    private final CourseSectionRepository sectionRepository;
    private final EnrollmentRepository enrollmentRepository;
    private final GradeRepository gradeRepository;
    private final TuitionInvoiceRepository tuitionRepository;
    private final UserRepository userRepository;
    private final LecturerRepository lecturerRepository;

    public String askAssistant(String question, Long studentId, String username, String role) {
        if (question == null || question.trim().isEmpty()) {
            return "Xin chào! Tôi là Trợ Lý Ảo AI Đào Tạo ICTU. Tôi có thể giúp bạn gợi ý môn học không trùng lịch, tra cứu TKB, tính thử điểm GPA hoặc thống kê số liệu đào tạo.";
        }

        String q = question.toLowerCase().trim();

        // 1. TÍNH NHÁP ĐIỂM TRỰC TIẾP NẾU NGƯỜI DÙNG NHẬP 4 CON SỐ (VD: "tính điểm 9 8.5 8 7.5")
        if (q.contains("tính điểm") || q.contains("tính thử") || q.contains("quy đổi")) {
            List<Double> nums = extractNumbers(q);
            if (nums.size() >= 4) {
                double cc = nums.get(0), lms = nums.get(1), th = nums.get(2), thi = nums.get(3);
                if (cc <= 10 && lms <= 10 && th <= 10 && thi <= 10) {
                    double raw = cc * 0.05 + lms * 0.15 + th * 0.30 + thi * 0.50;
                    double score10 = BigDecimal.valueOf(raw).setScale(1, RoundingMode.HALF_UP).doubleValue();
                    String letter = toLetterGrade(score10);
                    double gpa4 = toGpa4(score10);
                    return String.format(
                            "Kết quả mô phỏng điểm chuẩn quy chế ICTU:\n" +
                                    "• Thành phần: CC %.1f (5%%) | LMS %.1f (15%%) | TH %.1f (30%%) | Thi %.1f (50%%)\n" +
                                    "• Điểm tổng kết hệ 10: %.1f điểm\n" +
                                    "• Quy đổi điểm chữ: %s (Thang 4: %.1f)\n" +
                                    "• Kết quả: %s",
                            cc, lms, th, thi, score10, letter, gpa4,
                            score10 >= 4.0 ? "ĐẠT HỌC PHẦN" : "KHÔNG ĐẠT (HỌC LẠI)"
                    );
                }
            }
        }

        // 2. GỢI Ý MÔN HỌC KHÔNG TRÙNG LỊCH CHO SINH VIÊN
        if ((q.contains("gợi ý") || q.contains("nên học") || q.contains("đăng ký thêm")) && studentId != null) {
            List<Enrollment> myEnrs = enrollmentRepository.findByStudentIdAndStatus(studentId, "REGISTERED");
            int currentCredits = myEnrs.stream().mapToInt(e -> e.getSection().getCourse().getCredits()).sum();
            int remainingCredits = 25 - currentCredits;

            if (remainingCredits <= 0) {
                return "Bạn đã đăng ký đủ tối đa 25/25 tín chỉ trong học kỳ này nên không thể đăng ký thêm học phần mới.";
            }

            Set<Long> registeredCourseIds = myEnrs.stream()
                    .map(e -> e.getSection().getCourse().getId())
                    .collect(Collectors.toSet());

            List<CourseSection> suggestions = sectionRepository.findAll().stream()
                    .filter(s -> "OPEN".equalsIgnoreCase(s.getStatus()))
                    .filter(s -> !registeredCourseIds.contains(s.getCourse().getId()))
                    .filter(s -> s.getCourse().getCredits() <= remainingCredits)
                    .filter(s -> !hasScheduleConflict(myEnrs, s))
                    .limit(5)
                    .toList();

            if (suggestions.isEmpty()) {
                return String.format("Bạn hiện có %d/25 tín chỉ. Hiện không còn lớp học phần mở nào phù hợp quỹ tín chỉ và không trùng lịch của bạn.", currentCredits);
            }

            String listStr = suggestions.stream()
                    .map(s -> {
                        String sch = s.getSchedules().isEmpty() ? "Chưa xếp lịch" :
                                s.getSchedules().stream()
                                        .map(sc -> "Thứ " + sc.getDayOfWeek() + " (Tiết " + sc.getStartPeriod() + "-" + sc.getEndPeriod() + ")")
                                        .collect(Collectors.joining(", "));
                        return String.format("• %s - %s (%d TC) | %s | Còn %d chỗ",
                                s.getSectionCode(), s.getCourse().getName(), s.getCourse().getCredits(),
                                sch, (s.getMaxSeats() - s.getCurrentSeats()));
                    })
                    .collect(Collectors.joining("\n"));

            return String.format(
                    "Gợi ý học phần phù hợp cho bạn (Quỹ tín chỉ còn lại: %d TC, đã lọc trùng TKB):\n%s",
                    remainingCredits, listStr
            );
        }

        // 3. TRA CỨU THỜI KHÓA BIỂU & PHÒNG HỌC CÁ NHÂN
        if ((q.contains("lịch") || q.contains("thời khóa biểu") || q.contains("tkb") || q.contains("phòng học")) && studentId != null) {
            List<Enrollment> myEnrs = enrollmentRepository.findByStudentIdAndStatus(studentId, "REGISTERED");
            if (myEnrs.isEmpty()) {
                return "Bạn chưa đăng ký lớp học phần nào nên Thời khóa biểu tuần hiện đang trống.";
            }
            String scheduleList = myEnrs.stream()
                    .map(e -> {
                        String detail = e.getSection().getSchedules().stream()
                                .map(sc -> String.format("Thứ %d (Tiết %d–%d) tại Phòng %s",
                                        sc.getDayOfWeek(), sc.getStartPeriod(), sc.getEndPeriod(),
                                        sc.getRoom() != null ? sc.getRoom().getRoomCode() : "N/A"))
                                .collect(Collectors.joining("; "));
                        return String.format("• %s (%s): %s",
                                e.getSection().getCourse().getName(), e.getSection().getSectionCode(),
                                detail.isEmpty() ? "Chưa xếp lịch" : detail);
                    })
                    .collect(Collectors.joining("\n"));
            return "Lịch học chi tiết các học phần bạn đã đăng ký trong HK1 2026–2027:\n" + scheduleList;
        }

        // 4. THỐNG KÊ RIÊNG CHO GIẢNG VIÊN (ROLE_LECTURER)
        if ("ROLE_LECTURER".equals(role) && username != null &&
                (q.contains("thống kê") || q.contains("lớp") || q.contains("tiến độ") || q.contains("sinh viên") || q.contains("báo cáo"))) {
            User u = userRepository.findByUsername(username).orElse(null);
            Long lecturerId = (u != null) ? lecturerRepository.findByUserId(u.getId()).map(Lecturer::getId).orElse(null) : null;

            if (lecturerId != null) {
                List<Enrollment> myStudents = enrollmentRepository.findByStatus("REGISTERED").stream()
                        .filter(e -> lecturerId.equals(e.getSection().getLecturerId()))
                        .toList();
                List<Grade> myGrades = gradeRepository.findAll().stream()
                        .filter(g -> lecturerId.equals(g.getEnrollment().getSection().getLecturerId()))
                        .toList();

                String courseName = myStudents.isEmpty() ? "Chưa phân công" : myStudents.get(0).getSection().getCourse().getName();
                double avgScore = myGrades.stream().mapToDouble(g -> g.getTotalScore10().doubleValue()).average().orElse(0.0);
                long passedCount = myGrades.stream().filter(g -> g.getTotalScore10().doubleValue() >= 4.0).count();

                return String.format(
                        "Báo cáo thống kê học phần phụ trách (%s):\n" +
                                "• Tổng số sinh viên đăng ký: %d sinh viên.\n" +
                                "• Tiến độ chấm điểm: Đã nhập %d/%d sinh viên.\n" +
                                "• Điểm trung bình lớp (Hệ 10): %.2f điểm.\n" +
                                "• Tỷ lệ đạt học phần: %d/%d sinh viên đạt (từ điểm D trở lên).",
                        courseName, myStudents.size(), myGrades.size(), myStudents.size(),
                        avgScore, passedCount, myGrades.size()
                );
            }
        }

        // 5. BÁO CÁO TỔNG QUAN CHO PHÒNG ĐÀO TẠO (ROLE_ADMIN)
        if ("ROLE_ADMIN".equals(role) &&
                (q.contains("thống kê") || q.contains("báo cáo") || q.contains("tổng hợp") || q.contains("doanh thu") || q.contains("học phí"))) {
            List<CourseSection> allSections = sectionRepository.findAll();
            long openCount = allSections.stream().filter(s -> "OPEN".equalsIgnoreCase(s.getStatus())).count();
            long fullCount = allSections.stream().filter(s -> "FULL".equalsIgnoreCase(s.getStatus())).count();
            long activeEnrCount = enrollmentRepository.findByStatus("REGISTERED").size();

            List<TuitionInvoice> invoices = tuitionRepository.findAll();
            long paidCount = invoices.stream().filter(i -> "PAID".equalsIgnoreCase(i.getStatus())).count();
            long totalPaidMoney = invoices.stream()
                    .filter(i -> "PAID".equalsIgnoreCase(i.getStatus()))
                    .mapToLong(i -> i.getTotalAmount().longValue())
                    .sum();
            long totalUnpaidMoney = invoices.stream()
                    .filter(i -> !"PAID".equalsIgnoreCase(i.getStatus()))
                    .mapToLong(i -> i.getTotalAmount().longValue())
                    .sum();

            return String.format(
                    "Báo cáo tổng hợp công tác Đào tạo & Tài chính (HK1 2026–2027):\n" +
                            "• Quy mô lớp học phần: %d lớp (%d lớp OPEN, %d lớp FULL).\n" +
                            "• Tổng lượt đăng ký tín chỉ hợp lệ: %d lượt.\n" +
                            "• Tình hình thu học phí: %d/%d hóa đơn đã thanh toán (PAID).\n" +
                            "• Tổng học phí đã thu: %,d VNĐ | Công nợ chưa thu: %,d VNĐ.",
                    allSections.size(), openCount, fullCount, activeEnrCount,
                    paidCount, invoices.size(), totalPaidMoney, totalUnpaidMoney
            );
        }

        // 6. THỐNG KÊ TIẾN ĐỘ & GPA CÁ NHÂN CỦA SINH VIÊN
        if ((q.contains("tiến độ") || q.contains("của tôi") || q.contains("tư vấn") || q.contains("kết quả")) && studentId != null) {
            List<Enrollment> myEnrs = enrollmentRepository.findByStudentIdAndStatus(studentId, "REGISTERED");
            int totalCredits = myEnrs.stream().mapToInt(e -> e.getSection().getCourse().getCredits()).sum();
            List<Grade> myGrades = gradeRepository.findAll().stream()
                    .filter(g -> g.getEnrollment().getStudent().getId().equals(studentId))
                    .toList();

            double gpa4 = 0.0;
            if (!myGrades.isEmpty()) {
                int crSum = myGrades.stream().mapToInt(g -> g.getEnrollment().getSection().getCourse().getCredits()).sum();
                double weighted4 = myGrades.stream()
                        .mapToDouble(g -> g.getGpaPoint().doubleValue() * g.getEnrollment().getSection().getCourse().getCredits())
                        .sum();
                gpa4 = crSum > 0 ? weighted4 / crSum : 0.0;
            }

            return String.format(
                    "Tổng hợp tiến độ học tập cá nhân (HK1 2026–2027):\n" +
                            "• Số lớp đã đăng ký: %d lớp (%d/25 tín chỉ tối đa).\n" +
                            "• Học phí tạm tính: %,d VNĐ.\n" +
                            "• Số học phần đã có điểm: %d môn | GPA tích lũy hiện tại: %.2f / 4.00.",
                    myEnrs.size(), totalCredits, totalCredits * 450000L, myGrades.size(), gpa4
            );
        }

        // 7. TRA CỨU QUY CHẾ ICTU & DANH SÁCH LỚP CÒN CHỖ
        if (q.contains("điểm") || q.contains("công thức") || q.contains("gpa") || q.contains("thang 4")) {
            return "Quy chế tính điểm học phần tại ICTU:\n" +
                    "• Công thức: [ĐIỂM HP] = Chuyên cần (5%) + Điểm LMS (15%) + Thực hành (30%) + Thi kết thúc (50%).\n" +
                    "• Thang điểm 4: A (8.5–10 → 4.0), B+ (8.0–8.4 → 3.5), B (7.0–7.9 → 3.0), C+ (6.5–6.9 → 2.5), C (5.5–6.4 → 2.0), D+ (5.0–5.4 → 1.5), D (4.0–4.9 → 1.0), F (< 4.0 → 0.0).\n" +
                    "• Mẹo: Bạn có thể gõ \"tính điểm 9 8.5 8 7.5\" để AI tính thử điểm ngay!";
        }

        if (q.contains("tín chỉ") || q.contains("tối đa") || q.contains("quy chế")) {
            return "Quy định đăng ký học phần theo tín chỉ tại ICTU:\n" +
                    "• Tối đa 25 tín chỉ trong một học kỳ chính.\n" +
                    "• Hệ thống tự động chặn trùng mã học phần và trùng khung tiết trong tuần.\n" +
                    "• Có thể hủy học phần trong đợt điều chỉnh để hoàn trả sĩ số và cập nhật hóa đơn học phí.";
        }

        if (q.contains("học phí") || q.contains("tiền") || q.contains("nộp")) {
            return "Đơn giá học phí chuẩn áp dụng trên hệ thống là 450.000 VNĐ / 01 tín chỉ. Hóa đơn tự động cập nhật khi bạn đăng ký/hủy môn và được Phòng Đào tạo xác nhận PAID sau khi thanh toán.";
        }

        if (q.contains("lớp") || q.contains("còn chỗ") || q.contains("mở") || q.contains("môn")) {
            List<CourseSection> openSections = sectionRepository.findAll().stream()
                    .filter(s -> "OPEN".equalsIgnoreCase(s.getStatus()))
                    .limit(6)
                    .toList();
            if (openSections.isEmpty()) {
                return "Hiện tại tất cả các lớp học phần trong học kỳ đã đạt sĩ số tối đa.";
            }
            String listStr = openSections.stream()
                    .map(s -> String.format("• %s - %s (%d TC): còn %d/%d chỗ",
                            s.getSectionCode(), s.getCourse().getName(), s.getCourse().getCredits(),
                            (s.getMaxSeats() - s.getCurrentSeats()), s.getMaxSeats()))
                    .collect(Collectors.joining("\n"));
            return "Danh sách các lớp học phần đang mở đăng ký (OPEN):\n" + listStr;
        }

        return "Tôi có thể hỗ trợ bạn các nghiệp vụ sau:\n" +
                "• Sinh viên: \"Gợi ý môn học\", \"Xem lịch học của tôi\", \"Tiến độ của tôi\", \"Tính điểm 9 8.5 8 8\".\n" +
                "• Giảng viên & Phòng ĐT: \"Thống kê lớp của tôi\", \"Báo cáo tổng hợp đào tạo\".\n" +
                "• Quy chế ICTU: \"Công thức tính điểm\", \"Quy định tín chỉ\", \"Lớp còn chỗ\".";
    }

    private boolean hasScheduleConflict(List<Enrollment> existingList, CourseSection target) {
        for (Enrollment e : existingList) {
            for (ClassSchedule s1 : e.getSection().getSchedules()) {
                for (ClassSchedule s2 : target.getSchedules()) {
                    if (s1.getDayOfWeek().equals(s2.getDayOfWeek()) &&
                            s1.getStartPeriod() <= s2.getEndPeriod() && s2.getStartPeriod() <= s1.getEndPeriod()) {
                        return true;
                    }
                }
            }
        }
        return false;
    }

    private List<Double> extractNumbers(String text) {
        List<Double> result = new ArrayList<>();
        Matcher m = Pattern.compile("\\d+(\\.\\d+)?").matcher(text.replace(",", "."));
        while (m.find()) {
            result.add(Double.parseDouble(m.group()));
        }
        return result;
    }

    private String toLetterGrade(double score) {
        if (score >= 8.5) return "A";
        if (score >= 8.0) return "B+";
        if (score >= 7.0) return "B";
        if (score >= 6.5) return "C+";
        if (score >= 5.5) return "C";
        if (score >= 5.0) return "D+";
        if (score >= 4.0) return "D";
        return "F";
    }

    private double toGpa4(double score) {
        if (score >= 8.5) return 4.0;
        if (score >= 8.0) return 3.5;
        if (score >= 7.0) return 3.0;
        if (score >= 6.5) return 2.5;
        if (score >= 5.5) return 2.0;
        if (score >= 5.0) return 1.5;
        if (score >= 4.0) return 1.0;
        return 0.0;
    }
}