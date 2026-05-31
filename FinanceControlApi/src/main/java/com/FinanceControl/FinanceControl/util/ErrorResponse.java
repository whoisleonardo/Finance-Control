package com.FinanceControl.FinanceControl.util;

import com.fasterxml.jackson.annotation.JsonInclude;
import lombok.Builder;
import lombok.Getter;
import java.util.List;

@Getter
@Builder
@JsonInclude(JsonInclude.Include.NON_NULL)
public class ErrorResponse {
    @Builder.Default private boolean success = false;
    private Object data;
    private String message;
    @Builder.Default private String timestamp = java.time.Instant.now().toString();
    private List<String> errors;
}
