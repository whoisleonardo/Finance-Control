package com.FinanceControl.FinanceControl.domain.enums;

import com.fasterxml.jackson.annotation.JsonValue;

public enum SavingPace {
    SLOW("slow"), BALANCED("balanced"), FAST("fast");
    private final String code;
    SavingPace(String code) { this.code = code; }
    @JsonValue public String getCode() { return code; }
}
