package vn.edu.ictu.courseregistrationbackend.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import vn.edu.ictu.courseregistrationbackend.entity.User;
import java.util.Optional;

public interface UserRepository extends JpaRepository<User, Long> {
    Optional<User> findByUsername(String username);
}