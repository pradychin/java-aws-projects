package com.example.handler;

import com.amazonaws.services.lambda.runtime.Context;
import com.amazonaws.services.lambda.runtime.RequestHandler;
import java.util.Map;

public class HelloHandler implements RequestHandler<Map<String,Object>, String> {
    @Override
    public String handleRequest(Map<String, Object> event, Context context) {
        String name = "world";
        if (event != null && event.get("name") != null) {
            name = event.get("name").toString();
        }
        return "Hello, " + name + "!";
    }
}
