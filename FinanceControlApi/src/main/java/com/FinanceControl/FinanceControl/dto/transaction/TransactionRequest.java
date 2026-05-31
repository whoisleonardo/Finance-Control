package com.FinanceControl.FinanceControl.dto.transaction;

import com.FinanceControl.FinanceControl.domain.enums.*;
import com.fasterxml.jackson.annotation.JsonProperty;
import jakarta.validation.constraints.*;
import lombok.Data;
import java.math.BigDecimal;
import java.time.OffsetDateTime;
import java.util.UUID;

@Data
public class TransactionRequest {
    @NotBlank private String title;
    @NotNull @DecimalMin("0.01") private BigDecimal amount;
    @NotNull private TransactionKind kind;
    @NotNull private BudgetBucket bucket;
    private UUID categoryId;
    private UUID accountId;
    @NotNull private OffsetDateTime date;
    private String note;
    @JsonProperty("isPaid")
    private boolean isPaid = true;
    @JsonProperty("isRecurring")
    private boolean isRecurring = false;
}
