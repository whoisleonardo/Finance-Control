package com.FinanceControl.FinanceControl.dto.sync;

import lombok.Data;

import java.util.List;
import java.util.UUID;

@Data
public class PushRequest {
    private List<UUID> transactionIds;
    private List<UUID> wishIds;
}
