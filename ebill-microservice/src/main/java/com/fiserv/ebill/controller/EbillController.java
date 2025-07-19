package com.fiserv.ebill.controller;

import org.springframework.web.bind.annotation.*;
import com.fasterxml.jackson.databind.ObjectMapper;

import java.io.*;
import java.util.*;

@RestController
@RequestMapping("/ebill")
public class EbillController {

    private static final String EFS_MOUNT_PATH = "/mnt/efs";

    @GetMapping("/data")
    public Map<String, int[]> getEbillData() throws IOException, ClassNotFoundException {
        Map<String, int[]> fieldData = new HashMap<>();
        String[] fields = {"account_name", "account_number", "amount_due", "due_date"};

        for (String field : fields) {
            File file = new File(EFS_MOUNT_PATH + "/" + field + ".bin");
            if (file.exists()) {
                try (ObjectInputStream ois = new ObjectInputStream(new FileInputStream(file))) {
                    int[] coords = (int[]) ois.readObject();
                    fieldData.put(field, coords);
                }
            }
        }
        return fieldData;
    }
}
