package com.FinanceControl.FinanceControl.dto.reports;

import lombok.Builder;
import lombok.Data;

import java.math.BigDecimal;

@Data
@Builder
public class TrendDataPoint {
    private String month; // "YYYY-MM"
    private BigDecimal totalExpenses;
    private BigDecimal totalIncome;
    private int score;
}
