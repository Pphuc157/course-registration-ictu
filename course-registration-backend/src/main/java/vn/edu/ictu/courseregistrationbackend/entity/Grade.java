package vn.edu.ictu.courseregistrationbackend.entity;

import jakarta.persistence.*;
import lombok.Data;
import java.math.BigDecimal;

@Entity
@Table(name = "grades")
@Data
public class Grade {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @OneToOne
    @JoinColumn(name = "enrollment_id", nullable = false, unique = true)
    private Enrollment enrollment;

    @Column(name = "attendance_score", precision = 4, scale = 2)
    private BigDecimal attendanceScore;

    @Column(name = "lms_quiz_score", precision = 4, scale = 2)
    private BigDecimal lmsQuizScore;

    @Column(name = "skill_test_score", precision = 4, scale = 2)
    private BigDecimal skillTestScore;

    @Column(name = "final_exam_score", precision = 4, scale = 2)
    private BigDecimal finalExamScore;

    @Column(name = "total_score_10", precision = 4, scale = 2)
    private BigDecimal totalScore10;

    @Column(name = "letter_grade")
    private String letterGrade;

    @Column(name = "gpa_point", precision = 3, scale = 2)
    private BigDecimal gpaPoint;

    @Column(name = "is_locked", nullable = false)
    private Boolean isLocked = false;
}