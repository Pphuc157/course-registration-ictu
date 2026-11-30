package vn.edu.ictu.courseregistrationbackend.entity;

import jakarta.persistence.*;
import lombok.Data;

@Entity
@Table(name = "course_sections")
@Data
public class CourseSection {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "section_code", nullable = false, unique = true)
    private String sectionCode;

    @ManyToOne(fetch = FetchType.EAGER)
    @JoinColumn(name = "course_id", nullable = false)
    private Course course;

    @Column(name = "semester_id", nullable = false)
    private Long semesterId;

    @Column(name = "lecturer_id")
    private Long lecturerId;

    @Column(name = "max_seats", nullable = false)
    private Integer maxSeats;

    @Column(name = "current_seats", nullable = false)
    private Integer currentSeats;

    @Column(nullable = false)
    private String status;

    @OneToMany(mappedBy = "section", fetch = FetchType.EAGER)
    private java.util.List<ClassSchedule> schedules;
}