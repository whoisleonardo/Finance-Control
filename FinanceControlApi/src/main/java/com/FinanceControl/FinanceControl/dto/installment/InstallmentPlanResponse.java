package com.FinanceControl.FinanceControl.dto.installment;

import lombok.Data;
import java.math.BigDecimal;
import java.time.OffsetDateTime;
import java.util.UUID;

@Data
public class InstallmentPlanResponse {
    private UUID id;
    private String title;
    private BigDecimal totalAmount;
    private BigDecimal monthlyAmount;
    private int totalInstallments;
    private int paidInstallments;
    private UUID categoryId;
    private OffsetDateTime firstDate;
    private OffsetDateTime nextDueDate; // computed: firstDate + paidInstallments months
    private OffsetDateTime createdAt;
}
