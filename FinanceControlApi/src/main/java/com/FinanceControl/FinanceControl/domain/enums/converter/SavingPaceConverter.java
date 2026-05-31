package com.FinanceControl.FinanceControl.domain.enums.converter;

import com.FinanceControl.FinanceControl.domain.enums.SavingPace;
import jakarta.persistence.AttributeConverter;
import jakarta.persistence.Converter;
import java.util.Arrays;

@Converter(autoApply = true)
public class SavingPaceConverter implements AttributeConverter<SavingPace, String> {
    @Override
    public String convertToDatabaseColumn(SavingPace attribute) {
        return attribute == null ? null : attribute.getCode();
    }
    @Override
    public SavingPace convertToEntityAttribute(String dbData) {
        if (dbData == null) return null;
        return Arrays.stream(SavingPace.values())
            .filter(e -> e.getCode().equals(dbData))
            .findFirst().orElseThrow(() -> new IllegalArgumentException("Unknown SavingPace: " + dbData));
    }
}
