package com.FinanceControl.FinanceControl.domain.enums;

import com.fasterxml.jackson.annotation.JsonValue;

public enum AccountType {
    CHECKING("checking"), SAVINGS("savings"), CREDIT("credit"), INVESTMENT("investment");
    private final String code;
    AccountType(String code) { this.code = code; }
    @JsonValue public String getCode() { return code; }
}
