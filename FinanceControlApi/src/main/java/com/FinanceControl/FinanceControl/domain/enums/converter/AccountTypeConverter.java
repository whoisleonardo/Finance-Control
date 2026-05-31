package com.FinanceControl.FinanceControl.domain.enums.converter;

import com.FinanceControl.FinanceControl.domain.enums.AccountType;
import jakarta.persistence.AttributeConverter;
import jakarta.persistence.Converter;
import java.util.Arrays;

@Converter(autoApply = true)
public class AccountTypeConverter implements AttributeConverter<AccountType, String> {
    @Override
    public String convertToDatabaseColumn(AccountType attribute) {
        return attribute == null ? null : attribute.getCode();
    }
    @Override
    public AccountType convertToEntityAttribute(String dbData) {
        if (dbData == null) return null;
        return Arrays.stream(AccountType.values())
            .filter(e -> e.getCode().equals(dbData))
            .findFirst().orElseThrow(() -> new IllegalArgumentException("Unknown AccountType: " + dbData));
    }
}
