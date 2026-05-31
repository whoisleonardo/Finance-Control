package com.FinanceControl.FinanceControl.domain.enums;

import com.fasterxml.jackson.annotation.JsonValue;

public enum BudgetBucket {
    NEEDS("needs"), WANTS("wants"), SAVE("save"), NONE("none");
    private final String code;
    BudgetBucket(String code) { this.code = code; }
    @JsonValue public String getCode() { return code; }
}
