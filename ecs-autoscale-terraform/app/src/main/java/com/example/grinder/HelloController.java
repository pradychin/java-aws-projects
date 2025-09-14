package com.example.grinder;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;
import java.time.LocalDate;
import com.example.utils.SeasonUtil;

@RestController
public class HelloController {
    @GetMapping("/hello")
    public String hello() {
        return "hello from grinder — " + SeasonUtil.seasonalMessage(LocalDate.now());
    }
}
