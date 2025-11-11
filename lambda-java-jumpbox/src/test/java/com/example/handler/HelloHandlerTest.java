package com.example.handler;

import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.*;

import java.util.HashMap;

public class HelloHandlerTest {
    @Test
    public void testHello() {
        HelloHandler h = new HelloHandler();
        String out = h.handleRequest(new HashMap<>(), null);
        assertTrue(out.startsWith("Hello"));
    }
}
