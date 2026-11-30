package vn.edu.ictu.courseregistrationbackend.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import vn.edu.ictu.courseregistrationbackend.entity.Lecturer;

import java.util.Optional;

public interface LecturerRepository extends JpaRepository<Lecturer, Long> {
    Optional<Lecturer> findByUserId(Long userId);
}