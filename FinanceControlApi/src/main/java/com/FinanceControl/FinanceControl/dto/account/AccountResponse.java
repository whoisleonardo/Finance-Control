package com.FinanceControl.FinanceControl.dto.account;

import com.FinanceControl.FinanceControl.domain.enums.AccountType;
import com.fasterxml.jackson.annotation.JsonProperty;
import lombok.Data;
import java.math.BigDecimal;
import java.util.UUID;

@Data
public class AccountResponse {
    private UUID id;
    private String name;
    private AccountType type;
    private BigDecimal balance;
    private String currency;
    @JsonProperty("isDefault")
    private boolean isDefault;
}
