package com.FinanceControl.FinanceControl.service;

import com.FinanceControl.FinanceControl.dto.reports.MonthlySummaryResponse;
import com.FinanceControl.FinanceControl.dto.reports.TrendDataPoint;

import java.util.List;

public interface ReportsService {
    MonthlySummaryResponse getSummary(String month);
    List<TrendDataPoint> getTrend(int months);
}
