package com.example.utils;

import java.time.LocalDate;

public class SeasonUtil {
    public static String seasonalMessage(LocalDate date) {
        int m = date.getMonthValue();
        if (m == 12 || m <= 2) return "Stay warm — it's winter!";
        if (m <= 5) return "Spring vibes!";
        if (m <= 8) return "Summer time!";
        return "Cozy fall days!";
    }
}
