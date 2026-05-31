package com.FinanceControl.FinanceControl.domain.enums.converter;

import com.FinanceControl.FinanceControl.domain.enums.BudgetBucket;
import jakarta.persistence.AttributeConverter;
import jakarta.persistence.Converter;
import java.util.Arrays;

@Converter(autoApply = true)
public class BudgetBucketConverter implements AttributeConverter<BudgetBucket, String> {
    @Override
    public String convertToDatabaseColumn(BudgetBucket attribute) {
        return attribute == null ? null : attribute.getCode();
    }
    @Override
    public BudgetBucket convertToEntityAttribute(String dbData) {
        if (dbData == null) return null;
        return Arrays.stream(BudgetBucket.values())
            .filter(e -> e.getCode().equals(dbData))
            .findFirst().orElseThrow(() -> new IllegalArgumentException("Unknown BudgetBucket: " + dbData));
    }
}
