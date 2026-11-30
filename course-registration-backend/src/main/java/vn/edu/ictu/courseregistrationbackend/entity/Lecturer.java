package vn.edu.ictu.courseregistrationbackend.entity;

import jakarta.persistence.*;
import lombok.Data;

@Entity
@Table(name = "lecturers")
@Data
public class Lecturer {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "user_id")
    private Long userId;
}