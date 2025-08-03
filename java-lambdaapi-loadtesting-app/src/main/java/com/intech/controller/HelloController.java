package com.intech.controller;

import com.intech.service.HelloService;
import com.intech.model.Response;

public class HelloController {
    private final HelloService service = new HelloService();

    public Response handleRequest(String name) {
        String message = service.generateGreeting(name);
        return new Response(message);
    }
}
