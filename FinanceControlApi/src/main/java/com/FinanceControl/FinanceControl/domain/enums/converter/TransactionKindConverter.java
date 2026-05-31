package com.FinanceControl.FinanceControl.domain.enums.converter;

import com.FinanceControl.FinanceControl.domain.enums.TransactionKind;
import jakarta.persistence.AttributeConverter;
import jakarta.persistence.Converter;
import java.util.Arrays;

@Converter(autoApply = true)
public class TransactionKindConverter implements AttributeConverter<TransactionKind, String> {
    @Override
    public String convertToDatabaseColumn(TransactionKind attribute) {
        return attribute == null ? null : attribute.getCode();
    }
    @Override
    public TransactionKind convertToEntityAttribute(String dbData) {
        if (dbData == null) return null;
        return Arrays.stream(TransactionKind.values())
            .filter(e -> e.getCode().equals(dbData))
            .findFirst().orElseThrow(() -> new IllegalArgumentException("Unknown TransactionKind: " + dbData));
    }
}
