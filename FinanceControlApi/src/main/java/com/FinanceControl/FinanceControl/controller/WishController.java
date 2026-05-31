package com.FinanceControl.FinanceControl.controller;

import com.FinanceControl.FinanceControl.dto.wish.*;
import com.FinanceControl.FinanceControl.service.WishService;
import com.FinanceControl.FinanceControl.util.ApiResponse;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.*;
import org.springframework.web.bind.annotation.*;
import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/wishes")
@RequiredArgsConstructor
public class WishController {
    private final WishService wishService;

    @GetMapping
    public ResponseEntity<ApiResponse<List<WishResponse>>> getAll() {
        return ResponseEntity.ok(ApiResponse.ok(wishService.getAll()));
    }

    @GetMapping("/{id}")
    public ResponseEntity<ApiResponse<WishResponse>> getById(@PathVariable UUID id) {
        return ResponseEntity.ok(ApiResponse.ok(wishService.getById(id)));
    }

    @PostMapping
    public ResponseEntity<ApiResponse<WishResponse>> create(@Valid @RequestBody WishRequest req) {
        return ResponseEntity.status(HttpStatus.CREATED).body(ApiResponse.ok(wishService.create(req)));
    }

    @PutMapping("/{id}")
    public ResponseEntity<ApiResponse<WishResponse>> update(@PathVariable UUID id, @Valid @RequestBody WishRequest req) {
        return ResponseEntity.ok(ApiResponse.ok(wishService.update(id, req)));
    }

    @PatchMapping("/{id}/deposit")
    public ResponseEntity<ApiResponse<WishResponse>> deposit(@PathVariable UUID id, @Valid @RequestBody DepositRequest req) {
        return ResponseEntity.ok(ApiResponse.ok(wishService.deposit(id, req)));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> delete(@PathVariable UUID id) {
        wishService.delete(id);
        return ResponseEntity.noContent().build();
    }
}
