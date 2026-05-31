package com.FinanceControl.FinanceControl.dto.wish;

import com.FinanceControl.FinanceControl.domain.enums.SavingPace;
import jakarta.validation.constraints.*;
import lombok.Data;
import java.math.BigDecimal;
import java.util.UUID;

@Data
public class WishRequest {
    @NotBlank private String title;
    @NotNull @DecimalMin("0.01") private BigDecimal value;
    private UUID categoryId;
    private SavingPace paceRaw;
}
