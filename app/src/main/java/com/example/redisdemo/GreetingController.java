package com.example.redisdemo;

import java.util.Map;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RestController;

@RestController
public class GreetingController {

    private final GreetingService greetingService;

    public GreetingController(GreetingService greetingService) {
        this.greetingService = greetingService;
    }

    @GetMapping("/api/cache/hello/{name}")
    public Map<String, String> hello(@PathVariable String name) {
        return Map.of("message", greetingService.hello(name));
    }

    @DeleteMapping("/api/cache/hello/{name}")
    public Map<String, String> evict(@PathVariable String name) {
        greetingService.evict(name);
        return Map.of("status", "evicted", "name", name);
    }
}
