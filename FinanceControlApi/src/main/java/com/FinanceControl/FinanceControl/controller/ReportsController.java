package com.FinanceControl.FinanceControl.controller;

import com.FinanceControl.FinanceControl.dto.reports.MonthlySummaryResponse;
import com.FinanceControl.FinanceControl.dto.reports.TrendDataPoint;
import com.FinanceControl.FinanceControl.service.ReportsService;
import com.FinanceControl.FinanceControl.util.ApiResponse;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api/v1/reports")
@RequiredArgsConstructor
public class ReportsController {

    private final ReportsService reportsService;

    @GetMapping("/summary")
    public ResponseEntity<ApiResponse<MonthlySummaryResponse>> getSummary(
            @RequestParam(required = false) String month) {
        return ResponseEntity.ok(ApiResponse.ok(reportsService.getSummary(month)));
    }

    @GetMapping("/trend")
    public ResponseEntity<ApiResponse<List<TrendDataPoint>>> getTrend(
            @RequestParam(defaultValue = "6") int months) {
        return ResponseEntity.ok(ApiResponse.ok(reportsService.getTrend(months)));
    }
}
