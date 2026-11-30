package vn.edu.ictu.courseregistrationbackend.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import vn.edu.ictu.courseregistrationbackend.entity.ClassSchedule;

public interface ClassScheduleRepository extends JpaRepository<ClassSchedule, Long> {
}