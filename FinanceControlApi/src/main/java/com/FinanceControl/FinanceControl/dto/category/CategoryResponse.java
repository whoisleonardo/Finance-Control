package com.FinanceControl.FinanceControl.dto.category;

import com.FinanceControl.FinanceControl.domain.enums.BudgetBucket;
import lombok.Data;
import java.util.UUID;

@Data
public class CategoryResponse {
    private UUID id;
    private String name;
    private String sfSymbol;
    private BudgetBucket defaultBucket;
    private String colorHex;
    private boolean global; // true if userId IS NULL
}
