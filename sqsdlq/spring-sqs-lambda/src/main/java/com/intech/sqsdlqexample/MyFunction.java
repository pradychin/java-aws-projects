
package com.intech.sqsdlqexample;

import java.util.function.Consumer;

public class MyFunction implements Consumer<String> {
    @Override
    public void accept(String message) {
        System.out.println("Received message: " + message);
        if (message.contains("fail")) {
            throw new RuntimeException("Simulated failure for DLQ test.");
        }
        System.out.println("Message processed successfully.");
    }
}
