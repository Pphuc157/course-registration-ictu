package vn.edu.ictu.courseregistrationbackend.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import vn.edu.ictu.courseregistrationbackend.entity.Student;
import java.util.Optional;

public interface StudentRepository extends JpaRepository<Student, Long> {
    Optional<Student> findByStudentCode(String studentCode);
    Optional<Student> findByUserId(Long userId);
}