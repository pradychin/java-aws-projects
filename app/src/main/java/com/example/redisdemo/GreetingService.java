package com.example.redisdemo;

import java.time.Instant;
import org.springframework.cache.annotation.CacheEvict;
import org.springframework.cache.annotation.Cacheable;
import org.springframework.stereotype.Service;

@Service
public class GreetingService {

    @Cacheable(cacheNames = "greetings", key = "#name")
    public String hello(String name) {
        return "Hello " + name + " at " + Instant.now();
    }

    @CacheEvict(cacheNames = "greetings", key = "#name")
    public void evict(String name) {
        // Spring removes the cached value.
    }
}
