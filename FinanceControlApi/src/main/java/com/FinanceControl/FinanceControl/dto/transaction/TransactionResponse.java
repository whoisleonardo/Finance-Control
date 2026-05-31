package com.FinanceControl.FinanceControl.dto.transaction;

import com.FinanceControl.FinanceControl.domain.enums.*;
import com.fasterxml.jackson.annotation.JsonProperty;
import lombok.Data;
import java.math.BigDecimal;
import java.time.OffsetDateTime;
import java.util.UUID;

@Data
public class TransactionResponse {
    private UUID id;
    private String title;
    private BigDecimal amount;
    private TransactionKind kind;
    private BudgetBucket bucket;
    private UUID categoryId;
    private UUID accountId;
    private OffsetDateTime date;
    private String note;
    private UUID installmentPlanId;
    private Integer installmentIndex;
    @JsonProperty("isPaid")
    private boolean isPaid;
    @JsonProperty("isRecurring")
    private boolean isRecurring;
    private OffsetDateTime syncedAt;
    private OffsetDateTime createdAt;
    private OffsetDateTime updatedAt;
}
