package com.FinanceControl.FinanceControl.dto.reports;

import lombok.Builder;
import lombok.Data;

import java.math.BigDecimal;
import java.util.List;

@Data
@Builder
public class MonthlySummaryResponse {
    private String month; // "YYYY-MM"
    private BigDecimal monthlyIncome;
    private List<BucketSummary> buckets;
    private int totalScore;
    private BigDecimal totalExpenses;
    private BigDecimal totalIncome;
}
