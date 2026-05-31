package com.FinanceControl.FinanceControl.domain.enums;

import com.fasterxml.jackson.annotation.JsonValue;

public enum TransactionKind {
    EXPENSE("expense"), INCOME("income"), TRANSFER("transfer");
    private final String code;
    TransactionKind(String code) { this.code = code; }
    @JsonValue public String getCode() { return code; }
}
