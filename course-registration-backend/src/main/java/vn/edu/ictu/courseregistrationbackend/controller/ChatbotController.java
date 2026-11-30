package vn.edu.ictu.courseregistrationbackend.controller;

import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.GrantedAuthority;
import org.springframework.web.bind.annotation.*;
import vn.edu.ictu.courseregistrationbackend.service.ChatbotService;

import java.util.Map;

@RestController
@RequestMapping("/api/chatbot")
@RequiredArgsConstructor
public class ChatbotController {

    private final ChatbotService chatbotService;

    @PostMapping("/ask")
    public ResponseEntity<?> ask(@RequestBody Map<String, Object> payload, Authentication authentication) {
        String message = payload.get("message") != null ? payload.get("message").toString() : "";
        Long studentId = (payload.get("studentId") != null && !payload.get("studentId").toString().isBlank())
                ? Long.valueOf(payload.get("studentId").toString())
                : null;

        boolean hasValidAuth = authentication != null
                && authentication.isAuthenticated()
                && !"anonymousUser".equals(authentication.getName());

        String username = payload.get("username") != null
                ? payload.get("username").toString()
                : (hasValidAuth ? authentication.getName() : null);

        String role = payload.get("role") != null
                ? payload.get("role").toString()
                : (hasValidAuth ? authentication.getAuthorities().stream()
                .map(GrantedAuthority::getAuthority)
                .findFirst()
                .orElse(null) : null);

        String reply = chatbotService.askAssistant(message, studentId, username, role);
        return ResponseEntity.ok(Map.of("reply", reply));
    }
}