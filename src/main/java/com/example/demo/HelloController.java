package com.example.demo;

import java.util.Map;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
public class HelloController {

    @GetMapping("/api/hello")
    public Map<String, String> hello() {
        return Map.of(
            "message", "Hello! Your Spring Boot service is running in Docker.",
            "application", "jenkins-docker-demo",
            "status", "UP"
        );
    }
}
