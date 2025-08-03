package com.intech.service;

public class HelloService {
    public String generateGreeting(String name) {
        return "Hello, " + (name == null ? "World" : name) + "!";
    }
}
