package com.FinanceControl.FinanceControl.dto.auth;

import lombok.Builder;
import lombok.Data;
import java.math.BigDecimal;
import java.util.UUID;

@Data
@Builder
public class AuthResponse {
    private String accessToken;
    private String refreshToken;
    private UUID userId;
    private String email;
    private String userName;
    private BigDecimal monthlyIncome;
    private BigDecimal needsPct;
    private BigDecimal wantsPct;
    private BigDecimal savePct;
}
