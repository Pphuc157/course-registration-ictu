package vn.edu.ictu.courseregistrationbackend.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import vn.edu.ictu.courseregistrationbackend.entity.Course;

public interface CourseRepository extends JpaRepository<Course, Long> {
}