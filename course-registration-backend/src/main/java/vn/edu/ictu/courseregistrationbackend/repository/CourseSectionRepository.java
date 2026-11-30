package vn.edu.ictu.courseregistrationbackend.repository;

import jakarta.persistence.LockModeType;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import vn.edu.ictu.courseregistrationbackend.entity.CourseSection;
import java.util.Optional;

public interface CourseSectionRepository extends JpaRepository<CourseSection, Long> {
    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("SELECT cs FROM CourseSection cs WHERE cs.id = :id")
    Optional<CourseSection> findByIdWithLock(@Param("id") Long id);
}