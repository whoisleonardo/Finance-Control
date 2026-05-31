package com.FinanceControl.FinanceControl.dto.category;

import com.FinanceControl.FinanceControl.domain.enums.BudgetBucket;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.Data;

@Data
public class CategoryRequest {
    @NotBlank private String name;
    @NotBlank private String sfSymbol;
    @NotNull  private BudgetBucket defaultBucket;
    @NotBlank private String colorHex;
}
