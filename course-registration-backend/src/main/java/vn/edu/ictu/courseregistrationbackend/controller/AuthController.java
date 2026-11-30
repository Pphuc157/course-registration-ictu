package vn.edu.ictu.courseregistrationbackend.controller;

import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;
import vn.edu.ictu.courseregistrationbackend.entity.Role;
import vn.edu.ictu.courseregistrationbackend.entity.User;
import vn.edu.ictu.courseregistrationbackend.repository.CourseSectionRepository;
import vn.edu.ictu.courseregistrationbackend.repository.LecturerRepository;
import vn.edu.ictu.courseregistrationbackend.repository.StudentRepository;
import vn.edu.ictu.courseregistrationbackend.repository.UserRepository;
import vn.edu.ictu.courseregistrationbackend.security.JwtUtil;

import java.util.HashMap;
import java.util.Map;

@RestController
@RequestMapping("/api/auth")
@RequiredArgsConstructor
public class AuthController {

    private final UserRepository userRepository;
    private final StudentRepository studentRepository;
    private final LecturerRepository lecturerRepository;
    private final CourseSectionRepository sectionRepository;
    private final PasswordEncoder passwordEncoder;
    private final JwtUtil jwtUtil;

    @Transactional
    @PostMapping("/login")
    public ResponseEntity<?> login(@RequestBody Map<String, String> payload) {
        String username = payload.get("username");
        String rawPassword = payload.get("password");

        User user = userRepository.findByUsername(username).orElse(null);
        if (user == null) {
            return ResponseEntity.badRequest().body(Map.of("error", "Tài khoản không tồn tại trên hệ thống ICTU!"));
        }

        if (user.getPasswordHash().startsWith("$2a$10$dummy")) {
            user.setPasswordHash(passwordEncoder.encode("123456"));
            userRepository.save(user);
        }
        if (rawPassword == null || !passwordEncoder.matches(rawPassword, user.getPasswordHash())) {
            return ResponseEntity.badRequest().body(Map.of("error", "Mật khẩu không chính xác! (Mặc định: 123456)"));
        }

        String roleName = user.getRoles().stream().findFirst().map(Role::getName).orElse("ROLE_STUDENT");
        String token = jwtUtil.generateToken(user.getUsername(), roleName);

        Map<String, Object> response = new HashMap<>();
        response.put("token", token);
        response.put("userId", user.getId());
        response.put("username", user.getUsername());
        response.put("fullName", user.getFullName());
        response.put("role", roleName);

        studentRepository.findByUserId(user.getId())
                .ifPresent(st -> response.put("studentId", st.getId()));

        if ("ROLE_LECTURER".equals(roleName)) {
            lecturerRepository.findByUserId(user.getId()).ifPresent(lec -> {
                response.put("lecturerId", lec.getId());
                String assignedCourse = sectionRepository.findAll().stream()
                        .filter(s -> lec.getId().equals(s.getLecturerId()))
                        .findFirst()
                        .map(s -> s.getCourse().getCode() + " - " + s.getCourse().getName())
                        .orElse("Chưa phân công học phần");
                response.put("assignedCourse", assignedCourse);
            });
        }

        return ResponseEntity.ok(response);
    }

    @Transactional
    @PostMapping("/change-password")
    public ResponseEntity<?> changePassword(@RequestBody Map<String, String> payload) {
        String username = payload.get("username");
        String oldPassword = payload.get("oldPassword");
        String newPassword = payload.get("newPassword");

        User user = userRepository.findByUsername(username).orElse(null);
        if (user == null) {
            return ResponseEntity.badRequest().body(Map.of("error", "Không tìm thấy tài khoản!"));
        }
        if (oldPassword == null || !passwordEncoder.matches(oldPassword, user.getPasswordHash())) {
            return ResponseEntity.badRequest().body(Map.of("error", "Mật khẩu hiện tại không chính xác!"));
        }
        if (newPassword == null || newPassword.trim().length() < 6) {
            return ResponseEntity.badRequest().body(Map.of("error", "Mật khẩu mới phải có ít nhất 6 ký tự!"));
        }

        user.setPasswordHash(passwordEncoder.encode(newPassword.trim()));
        userRepository.save(user);
        return ResponseEntity.ok(Map.of("message", "Đổi mật khẩu thành công! Vui lòng sử dụng mật khẩu mới ở lần đăng nhập sau."));
    }
}