package com.FinanceControl.FinanceControl.dto.sync;

import lombok.Builder;
import lombok.Data;

import java.time.OffsetDateTime;

@Data
@Builder
public class PushResponse {
    private int syncedTransactions;
    private int syncedWishes;
    private OffsetDateTime syncedAt;
}
