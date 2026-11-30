package vn.edu.ictu.courseregistrationbackend.controller;

import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;
import vn.edu.ictu.courseregistrationbackend.repository.EnrollmentRepository;
import vn.edu.ictu.courseregistrationbackend.service.RegistrationService;

import java.util.Map;

@RestController
@RequestMapping("/api")
@RequiredArgsConstructor
public class CourseRegistrationController {

    private final RegistrationService registrationService;
    private final EnrollmentRepository enrollmentRepository;

    @GetMapping("/sections")
    public ResponseEntity<?> getAllSections() {
        return ResponseEntity.ok(registrationService.getAllSections());
    }

    @GetMapping("/students/{studentId}/enrollments")
    public ResponseEntity<?> getStudentEnrollments(@PathVariable Long studentId) {
        return ResponseEntity.ok(registrationService.getStudentEnrollments(studentId));
    }

    @GetMapping("/enrollments/active")
    public ResponseEntity<?> getActiveEnrollments(Authentication authentication) {
        if (authentication != null && authentication.getAuthorities().stream()
                .anyMatch(a -> a.getAuthority().equals("ROLE_LECTURER"))) {
            return ResponseEntity.ok(registrationService.getEnrollmentsForLecturer(authentication.getName()));
        }
        return ResponseEntity.ok(enrollmentRepository.findByStatus("REGISTERED"));
    }

    @GetMapping("/students/{studentId}/tuition")
    public ResponseEntity<?> getStudentTuition(@PathVariable Long studentId) {
        return ResponseEntity.ok(registrationService.getStudentTuition(studentId, 1L));
    }

    @PostMapping("/registrations")
    public ResponseEntity<?> registerCourse(@RequestBody Map<String, Long> payload) {
        try {
            return ResponseEntity.ok(
                    registrationService.registerCourse(payload.get("studentId"), payload.get("sectionId"))
            );
        } catch (RuntimeException e) {
            return ResponseEntity.badRequest().body(Map.of("error", e.getMessage()));
        }
    }

    @DeleteMapping("/registrations/{enrollmentId}")
    public ResponseEntity<?> dropCourse(@PathVariable Long enrollmentId) {
        try {
            registrationService.dropCourse(enrollmentId);
            return ResponseEntity.ok(Map.of("message", "Hủy học phần thành công"));
        } catch (RuntimeException e) {
            return ResponseEntity.badRequest().body(Map.of("error", e.getMessage()));
        }
    }

    @GetMapping("/grades")
    public ResponseEntity<?> getAllGrades(Authentication authentication) {
        if (authentication != null && authentication.getAuthorities().stream()
                .anyMatch(a -> a.getAuthority().equals("ROLE_LECTURER"))) {
            return ResponseEntity.ok(registrationService.getGradesForLecturer(authentication.getName()));
        }
        return ResponseEntity.ok(registrationService.getAllGrades());
    }

    @PostMapping("/grades/calculate")
    public ResponseEntity<?> calculateGrade(@RequestBody Map<String, Object> payload, Authentication authentication) {
        try {
            Long enrollmentId = Long.valueOf(payload.get("enrollmentId").toString());
            double cc = Double.parseDouble(payload.get("cc").toString());
            double lms = Double.parseDouble(payload.get("lms").toString());
            double th = Double.parseDouble(payload.get("th").toString());
            double thi = Double.parseDouble(payload.get("thi").toString());
            String username = (authentication != null) ? authentication.getName() : null;
            return ResponseEntity.ok(registrationService.calculateAndSaveGrade(enrollmentId, cc, lms, th, thi, username));
        } catch (RuntimeException e) {
            return ResponseEntity.badRequest().body(Map.of("error", e.getMessage()));
        }
    }

    // ==================== API QUẢN TRỊ PHÒNG ĐÀO TẠO (ROLE_ADMIN) ====================

    @GetMapping("/admin/tuitions")
    public ResponseEntity<?> getAllTuitions() {
        return ResponseEntity.ok(registrationService.getAllTuitions());
    }

    @PostMapping("/admin/tuitions/{invoiceId}/pay")
    public ResponseEntity<?> confirmTuitionPayment(@PathVariable Long invoiceId) {
        try {
            return ResponseEntity.ok(registrationService.confirmTuitionPayment(invoiceId));
        } catch (RuntimeException e) {
            return ResponseEntity.badRequest().body(Map.of("error", e.getMessage()));
        }
    }

    @PutMapping("/admin/grades/{gradeId}/lock")
    public ResponseEntity<?> toggleGradeLock(@PathVariable Long gradeId) {
        try {
            return ResponseEntity.ok(registrationService.toggleGradeLock(gradeId));
        } catch (RuntimeException e) {
            return ResponseEntity.badRequest().body(Map.of("error", e.getMessage()));
        }
    }

    @PostMapping("/admin/sections")
    public ResponseEntity<?> createSection(@RequestBody Map<String, Object> payload) {
        try {
            return ResponseEntity.ok(registrationService.createSectionWithSchedule(payload));
        } catch (RuntimeException e) {
            return ResponseEntity.badRequest().body(Map.of("error", e.getMessage()));
        }
    }
}