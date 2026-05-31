package com.FinanceControl.FinanceControl.dto.installment;

import com.FinanceControl.FinanceControl.domain.enums.BudgetBucket;
import jakarta.validation.constraints.*;
import lombok.Data;
import java.math.BigDecimal;
import java.time.OffsetDateTime;
import java.util.UUID;

@Data
public class InstallmentCreateRequest {
    @NotBlank private String title;
    @NotNull @DecimalMin("0.01") private BigDecimal totalAmount;
    @NotNull @Min(1) private Integer totalInstallments;
    @NotNull private BudgetBucket bucket;
    private UUID categoryId;
    private UUID accountId;
    @NotNull private OffsetDateTime startDate;
}
