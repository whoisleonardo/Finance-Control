package com.FinanceControl.FinanceControl.dto.account;

import com.FinanceControl.FinanceControl.domain.enums.AccountType;
import com.fasterxml.jackson.annotation.JsonProperty;
import jakarta.validation.constraints.*;
import lombok.Data;
import java.math.BigDecimal;

@Data
public class AccountRequest {
    @NotBlank private String name;
    @NotNull  private AccountType type;
    private BigDecimal balance;
    private String currency;
    @JsonProperty("isDefault")
    private boolean isDefault;
}
