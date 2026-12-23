package vn.edu.ictu.courseregistrationbackend.service;

import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.edu.ictu.courseregistrationbackend.entity.*;
import vn.edu.ictu.courseregistrationbackend.repository.*;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;

@Service
@RequiredArgsConstructor
public class RegistrationService {

    private static final BigDecimal CREDIT_PRICE = BigDecimal.valueOf(674100); // 674.100đ/tín chỉ (tham chiếu TOS331/TOS343)
    private final CourseSectionRepository sectionRepository;
    private final StudentRepository studentRepository;
    private final EnrollmentRepository enrollmentRepository;
    private final GradeRepository gradeRepository;
    private final TuitionInvoiceRepository tuitionRepository;
    private final CourseRepository courseRepository;
    private final RoomRepository roomRepository;
    private final ClassScheduleRepository scheduleRepository;
    private final UserRepository userRepository;
    private final LecturerRepository lecturerRepository;

    public List<CourseSection> getAllSections() {
        return sectionRepository.findAll();
    }

    public List<Enrollment> getStudentEnrollments(Long studentId) {
        return enrollmentRepository.findByStudentIdAndStatus(studentId, "REGISTERED");
    }

    public List<Grade> getAllGrades() {
        return gradeRepository.findAll();
    }

    public Long getLecturerIdByUsername(String username) {
        User user = userRepository.findByUsername(username)
                .orElseThrow(() -> new RuntimeException("Không tìm thấy tài khoản giảng viên!"));
        return lecturerRepository.findByUserId(user.getId())
                .map(Lecturer::getId)
                .orElseThrow(() -> new RuntimeException("Tài khoản chưa được liên kết hồ sơ giảng viên!"));
    }

    public List<Enrollment> getEnrollmentsForLecturer(String username) {
        Long lecturerId = getLecturerIdByUsername(username);
        return enrollmentRepository.findByStatus("REGISTERED").stream()
                .filter(e -> lecturerId.equals(e.getSection().getLecturerId()))
                .toList();
    }

    public List<Grade> getGradesForLecturer(String username) {
        Long lecturerId = getLecturerIdByUsername(username);
        return gradeRepository.findAll().stream()
                .filter(g -> lecturerId.equals(g.getEnrollment().getSection().getLecturerId()))
                .toList();
    }

    public TuitionInvoice getStudentTuition(Long studentId, Long semesterId) {
        return tuitionRepository.findByStudentIdAndSemesterId(studentId, semesterId)
                .orElseGet(() -> {
                    TuitionInvoice empty = new TuitionInvoice();
                    empty.setStudentId(studentId);
                    empty.setSemesterId(semesterId);
                    return empty;
                });
    }

    @Transactional
    public Enrollment registerCourse(Long studentId, Long sectionId) {
        Student student = studentRepository.findById(studentId)
                .orElseThrow(() -> new RuntimeException("Không tìm thấy sinh viên ID: " + studentId));

        // Kiểm tra xem đã từng có bản ghi đăng ký (kể cả trạng thái DROPPED) chưa
        Enrollment existingRecord = enrollmentRepository.findByStudentIdAndSectionId(studentId, sectionId).orElse(null);
        if (existingRecord != null && "REGISTERED".equalsIgnoreCase(existingRecord.getStatus())) {
            throw new RuntimeException("Sinh viên đã đăng ký lớp học phần này rồi!");
        }

        CourseSection targetSection = sectionRepository.findByIdWithLock(sectionId)
                .orElseThrow(() -> new RuntimeException("Không tìm thấy lớp học phần ID: " + sectionId));

        if (!"OPEN".equalsIgnoreCase(targetSection.getStatus()) || targetSection.getCurrentSeats() >= targetSection.getMaxSeats()) {
            throw new RuntimeException("Lớp học phần đã đầy sĩ số hoặc đã đóng đăng ký!");
        }

        // 1. Kiểm tra trùng lịch học và giới hạn tối đa 25 tín chỉ/học kỳ
        List<Enrollment> currentEnrollments = enrollmentRepository.findByStudentIdAndStatus(studentId, "REGISTERED");
        int currentCredits = 0;
        for (Enrollment existing : currentEnrollments) {
            currentCredits += existing.getSection().getCourse().getCredits();
            if (existing.getSection().getCourse().getId().equals(targetSection.getCourse().getId())) {
                throw new RuntimeException("Bạn đã đăng ký một lớp khác của học phần " + targetSection.getCourse().getCode() + "!");
            }
            for (ClassSchedule s1 : existing.getSection().getSchedules()) {
                for (ClassSchedule s2 : targetSection.getSchedules()) {
                    boolean sameDay = s1.getDayOfWeek().equals(s2.getDayOfWeek());
                    boolean overlapPeriod = s1.getStartPeriod() <= s2.getEndPeriod() && s2.getStartPeriod() <= s1.getEndPeriod();
                    if (sameDay && overlapPeriod) {
                        throw new RuntimeException("Trùng thời khóa biểu Thứ " + s2.getDayOfWeek() +
                                " (Tiết " + s2.getStartPeriod() + "-" + s2.getEndPeriod() + ") với lớp " +
                                existing.getSection().getSectionCode());
                    }
                }
            }
        }
        int targetCredits = targetSection.getCourse().getCredits();
        if (currentCredits + targetCredits > 25) {
            throw new RuntimeException("Vượt quá giới hạn tối đa 25 tín chỉ/học kỳ theo quy chế ICTU! (Đã đăng ký: " + currentCredits + " TC)");
        }

        // 2. Tăng sĩ số lớp học phần
        targetSection.setCurrentSeats(targetSection.getCurrentSeats() + 1);
        if (targetSection.getCurrentSeats().equals(targetSection.getMaxSeats())) {
            targetSection.setStatus("FULL");
        }
        sectionRepository.save(targetSection);

        // 3. Kích hoạt lại bản ghi cũ nếu từng hủy, ngược lại tạo mới
        Enrollment enrollment = (existingRecord != null) ? existingRecord : new Enrollment();
        enrollment.setStudent(student);
        enrollment.setSection(targetSection);
        enrollment.setRegisteredAt(LocalDateTime.now());
        enrollment.setStatus("REGISTERED");
        Enrollment saved = enrollmentRepository.save(enrollment);

        // 4. Tự động cập nhật hóa đơn học phí
        updateTuition(studentId, targetSection.getSemesterId(), targetSection.getCourse().getCredits());

        return saved;
    }

    @Transactional
    public void dropCourse(Long enrollmentId) {
        Enrollment enrollment = enrollmentRepository.findById(enrollmentId)
                .orElseThrow(() -> new RuntimeException("Không tìm thấy lượt đăng ký!"));

        if (!"REGISTERED".equals(enrollment.getStatus())) {
            throw new RuntimeException("Học phần này đã được hủy trước đó!");
        }

        CourseSection section = sectionRepository.findByIdWithLock(enrollment.getSection().getId())
                .orElseThrow(() -> new RuntimeException("Không tìm thấy lớp học phần!"));

        section.setCurrentSeats(Math.max(0, section.getCurrentSeats() - 1));
        if ("FULL".equals(section.getStatus()) && section.getCurrentSeats() < section.getMaxSeats()) {
            section.setStatus("OPEN");
        }
        sectionRepository.save(section);

        enrollment.setStatus("DROPPED");
        enrollmentRepository.save(enrollment);

        // Trừ tín chỉ và tiền học phí tương ứng
        updateTuition(enrollment.getStudent().getId(), section.getSemesterId(), -section.getCourse().getCredits());
    }

    private void updateTuition(Long studentId, Long semesterId, int deltaCredits) {
        TuitionInvoice invoice = tuitionRepository.findByStudentIdAndSemesterId(studentId, semesterId)
                .orElseGet(() -> {
                    TuitionInvoice inv = new TuitionInvoice();
                    inv.setStudentId(studentId);
                    inv.setSemesterId(semesterId);
                    return inv;
                });

        int newCredits = Math.max(0, invoice.getTotalCredits() + deltaCredits);
        invoice.setTotalCredits(newCredits);
        invoice.setTotalAmount(CREDIT_PRICE.multiply(BigDecimal.valueOf(newCredits)));
        invoice.setUpdatedAt(LocalDateTime.now());
        tuitionRepository.save(invoice);
    }

    @Transactional
    public Grade calculateAndSaveGrade(Long enrollmentId, double cc, double lms, double th, double thi, String username) {
        Enrollment enrollment = enrollmentRepository.findById(enrollmentId)
                .orElseThrow(() -> new RuntimeException("Không tìm thấy lượt đăng ký ID: " + enrollmentId));

        if (username != null) {
            Long lecturerId = getLecturerIdByUsername(username);
            if (!lecturerId.equals(enrollment.getSection().getLecturerId())) {
                throw new RuntimeException("Từ chối truy cập: Bạn chỉ được nhập điểm cho học phần mình phụ trách!");
            }
        }

        Grade grade = gradeRepository.findByEnrollmentId(enrollmentId).orElse(new Grade());
        if (Boolean.TRUE.equals(grade.getIsLocked())) {
            throw new RuntimeException("Bảng điểm học phần này đã được Phòng Đào tạo khóa sổ, không thể chỉnh sửa!");
        }

        double rawTotal = cc * 0.05 + lms * 0.15 + th * 0.30 + thi * 0.50;
        BigDecimal total10 = BigDecimal.valueOf(rawTotal).setScale(1, RoundingMode.HALF_UP);
        double score = total10.doubleValue();

        String letter;
        double gpa4;
        if (score >= 8.5) { letter = "A"; gpa4 = 4.0; }
        else if (score >= 8.0) { letter = "B+"; gpa4 = 3.5; }
        else if (score >= 7.0) { letter = "B"; gpa4 = 3.0; }
        else if (score >= 6.5) { letter = "C+"; gpa4 = 2.5; }
        else if (score >= 5.5) { letter = "C"; gpa4 = 2.0; }
        else if (score >= 5.0) { letter = "D+"; gpa4 = 1.5; }
        else if (score >= 4.0) { letter = "D"; gpa4 = 1.0; }
        else { letter = "F"; gpa4 = 0.0; }

        grade.setEnrollment(enrollment);
        grade.setAttendanceScore(BigDecimal.valueOf(cc));
        grade.setLmsQuizScore(BigDecimal.valueOf(lms));
        grade.setSkillTestScore(BigDecimal.valueOf(th));
        grade.setFinalExamScore(BigDecimal.valueOf(thi));
        grade.setTotalScore10(total10);
        grade.setLetterGrade(letter);
        grade.setGpaPoint(BigDecimal.valueOf(gpa4));

        return gradeRepository.save(grade);
    }

    // ==================== CÁC NGHIỆP VỤ QUẢN TRỊ PHÒNG ĐÀO TẠO (ROLE_ADMIN) ====================

    public List<TuitionInvoice> getAllTuitions() {
        return tuitionRepository.findAll();
    }

    @Transactional
    public TuitionInvoice confirmTuitionPayment(Long invoiceId) {
        TuitionInvoice invoice = tuitionRepository.findById(invoiceId)
                .orElseThrow(() -> new RuntimeException("Không tìm thấy hóa đơn học phí ID: " + invoiceId));
        invoice.setStatus("PAID");
        invoice.setUpdatedAt(LocalDateTime.now());
        return tuitionRepository.save(invoice);
    }

    @Transactional
    public Grade toggleGradeLock(Long gradeId) {
        Grade grade = gradeRepository.findById(gradeId)
                .orElseThrow(() -> new RuntimeException("Không tìm thấy bản ghi điểm ID: " + gradeId));
        grade.setIsLocked(!Boolean.TRUE.equals(grade.getIsLocked()));
        return gradeRepository.save(grade);
    }

    @Transactional
    public CourseSection createSectionWithSchedule(Map<String, Object> payload) {
        String sectionCode = payload.get("sectionCode").toString().trim();
        Long courseId = Long.valueOf(payload.get("courseId").toString());
        Integer maxSeats = Integer.valueOf(payload.get("maxSeats").toString());
        Long roomId = Long.valueOf(payload.get("roomId").toString());
        Integer dayOfWeek = Integer.valueOf(payload.get("dayOfWeek").toString());
        Integer startPeriod = Integer.valueOf(payload.get("startPeriod").toString());
        Integer endPeriod = Integer.valueOf(payload.get("endPeriod").toString());

        Course course = courseRepository.findById(courseId)
                .orElseThrow(() -> new RuntimeException("Không tìm thấy học phần ID: " + courseId));
        Room room = roomRepository.findById(roomId)
                .orElseThrow(() -> new RuntimeException("Không tìm thấy phòng học ID: " + roomId));

        Long assignedLecturerId = sectionRepository.findAll().stream()
                .filter(s -> s.getCourse().getId().equals(courseId) && s.getLecturerId() != null)
                .map(CourseSection::getLecturerId)
                .findFirst()
                .orElse(1L);

        CourseSection section = new CourseSection();
        section.setSectionCode(sectionCode);
        section.setCourse(course);
        section.setSemesterId(1L);
        section.setLecturerId(assignedLecturerId);
        section.setMaxSeats(maxSeats);
        section.setCurrentSeats(0);
        section.setStatus("OPEN");
        CourseSection savedSection = sectionRepository.save(section);

        ClassSchedule schedule = new ClassSchedule();
        schedule.setSection(savedSection);
        schedule.setRoom(room);
        schedule.setDayOfWeek(dayOfWeek);
        schedule.setStartPeriod(startPeriod);
        schedule.setEndPeriod(endPeriod);
        scheduleRepository.save(schedule);

        return savedSection;
    }
}