package com.FinanceControl.FinanceControl.dto.auth;

import jakarta.validation.constraints.*;
import lombok.Data;
import java.math.BigDecimal;

@Data
public class RegisterRequest {
    @NotBlank @Email
    private String email;

    @NotBlank @Size(min = 6)
    private String password;

    private String userName;

    @DecimalMin("0") @DecimalMax("99999999999999999.99")
    private BigDecimal monthlyIncome;

    // pcts must sum to 1.0 — validated in service
    private BigDecimal needsPct;
    private BigDecimal wantsPct;
    private BigDecimal savePct;
}
