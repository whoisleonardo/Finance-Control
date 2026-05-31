package com.FinanceControl.FinanceControl.controller;

import com.FinanceControl.FinanceControl.dto.sync.PullResponse;
import com.FinanceControl.FinanceControl.dto.sync.PushRequest;
import com.FinanceControl.FinanceControl.dto.sync.PushResponse;
import com.FinanceControl.FinanceControl.kafka.SyncProducer;
import com.FinanceControl.FinanceControl.security.CustomUserDetails;
import com.FinanceControl.FinanceControl.service.SyncService;
import com.FinanceControl.FinanceControl.util.ApiResponse;
import lombok.RequiredArgsConstructor;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.time.OffsetDateTime;
import java.util.Optional;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/sync")
@RequiredArgsConstructor
public class SyncController {
    private final SyncService syncService;
    private final Optional<SyncProducer> syncProducer;

    private UUID getCurrentUserId() {
        var auth = SecurityContextHolder.getContext().getAuthentication();
        return ((CustomUserDetails) auth.getPrincipal()).getId();
    }

    @PostMapping("/push")
    public ResponseEntity<ApiResponse<PushResponse>> push(@RequestBody PushRequest request) {
        PushResponse response = syncService.push(request);
        syncProducer.ifPresent(p -> p.pushCompleted(getCurrentUserId(), response.getSyncedAt(),
                response.getSyncedTransactions() + response.getSyncedWishes()));
        return ResponseEntity.ok(ApiResponse.ok(response));
    }

    @GetMapping("/pull")
    public ResponseEntity<ApiResponse<PullResponse>> pull(
            @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE_TIME) OffsetDateTime since) {
        PullResponse response = syncService.pull(since);
        syncProducer.ifPresent(p -> p.pullRequested(getCurrentUserId(), since));
        return ResponseEntity.ok(ApiResponse.ok(response));
    }
}
