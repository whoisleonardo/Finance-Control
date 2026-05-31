package com.FinanceControl.FinanceControl.controller;

import com.FinanceControl.FinanceControl.dto.installment.*;
import com.FinanceControl.FinanceControl.service.InstallmentService;
import com.FinanceControl.FinanceControl.util.ApiResponse;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.*;
import org.springframework.web.bind.annotation.*;
import java.util.List;
import java.util.UUID;

@RestController
@RequiredArgsConstructor
public class InstallmentController {
    private final InstallmentService installmentService;

    @PostMapping("/api/v1/transactions/installments")
    public ResponseEntity<ApiResponse<InstallmentPlanResponse>> create(@Valid @RequestBody InstallmentCreateRequest req) {
        return ResponseEntity.status(HttpStatus.CREATED).body(ApiResponse.ok(installmentService.create(req)));
    }

    @GetMapping("/api/v1/installments")
    public ResponseEntity<ApiResponse<List<InstallmentPlanResponse>>> getActive() {
        return ResponseEntity.ok(ApiResponse.ok(installmentService.getActive()));
    }

    @GetMapping("/api/v1/installments/{id}")
    public ResponseEntity<ApiResponse<InstallmentPlanResponse>> getById(@PathVariable UUID id) {
        return ResponseEntity.ok(ApiResponse.ok(installmentService.getById(id)));
    }

    @DeleteMapping("/api/v1/installments/{id}")
    public ResponseEntity<Void> delete(@PathVariable UUID id) {
        installmentService.delete(id);
        return ResponseEntity.noContent().build();
    }
}
