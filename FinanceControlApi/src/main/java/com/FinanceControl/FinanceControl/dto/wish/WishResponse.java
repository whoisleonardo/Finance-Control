package com.FinanceControl.FinanceControl.dto.wish;

import com.FinanceControl.FinanceControl.domain.enums.SavingPace;
import lombok.Data;
import java.math.BigDecimal;
import java.time.OffsetDateTime;
import java.util.UUID;

@Data
public class WishResponse {
    private UUID id;
    private String title;
    private BigDecimal value;
    private BigDecimal saved;
    private UUID categoryId;
    private SavingPace paceRaw;
    private OffsetDateTime syncedAt;
    private OffsetDateTime createdAt;
    private OffsetDateTime updatedAt;
}
