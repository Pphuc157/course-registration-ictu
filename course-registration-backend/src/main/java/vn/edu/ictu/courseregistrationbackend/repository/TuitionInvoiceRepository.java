package vn.edu.ictu.courseregistrationbackend.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import vn.edu.ictu.courseregistrationbackend.entity.TuitionInvoice;
import java.util.Optional;

public interface TuitionInvoiceRepository extends JpaRepository<TuitionInvoice, Long> {
    Optional<TuitionInvoice> findByStudentIdAndSemesterId(Long studentId, Long semesterId);
}