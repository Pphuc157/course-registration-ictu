package vn.edu.ictu.courseregistrationbackend.entity;

import jakarta.persistence.*;
import lombok.Data;

@Entity
@Table(name = "rooms")
@Data
public class Room {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "room_code", nullable = false, unique = true)
    private String roomCode;

    @Column(nullable = false)
    private String building;

    @Column(nullable = false)
    private Integer capacity;

    @Column(name = "room_type", nullable = false)
    private String roomType;
}