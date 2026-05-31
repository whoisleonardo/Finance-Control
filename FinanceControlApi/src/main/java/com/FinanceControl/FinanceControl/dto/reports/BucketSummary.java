package com.FinanceControl.FinanceControl.dto.reports;

import com.FinanceControl.FinanceControl.domain.enums.BudgetBucket;
import lombok.Builder;
import lombok.Data;

import java.math.BigDecimal;

@Data
@Builder
public class BucketSummary {
    private BudgetBucket bucket;
    private BigDecimal limit;
    private BigDecimal used;
    private BigDecimal remaining;
    private double ratio;
    private int score;
}
