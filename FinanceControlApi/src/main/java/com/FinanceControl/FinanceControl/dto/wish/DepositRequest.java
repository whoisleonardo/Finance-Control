package com.FinanceControl.FinanceControl.dto.wish;

import jakarta.validation.constraints.*;
import lombok.Data;
import java.math.BigDecimal;

@Data
public class DepositRequest {
    @NotNull @DecimalMin("0.01") private BigDecimal amount;
}
