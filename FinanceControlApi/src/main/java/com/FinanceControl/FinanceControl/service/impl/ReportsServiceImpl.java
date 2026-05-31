package com.FinanceControl.FinanceControl.service.impl;

import com.FinanceControl.FinanceControl.domain.entity.UserProfile;
import com.FinanceControl.FinanceControl.domain.enums.BudgetBucket;
import com.FinanceControl.FinanceControl.domain.enums.TransactionKind;
import com.FinanceControl.FinanceControl.domain.exception.ResourceNotFoundException;
import com.FinanceControl.FinanceControl.domain.repository.TransactionRepository;
import com.FinanceControl.FinanceControl.domain.repository.UserRepository;
import com.FinanceControl.FinanceControl.dto.reports.BucketSummary;
import com.FinanceControl.FinanceControl.dto.reports.MonthlySummaryResponse;
import com.FinanceControl.FinanceControl.dto.reports.TrendDataPoint;
import com.FinanceControl.FinanceControl.security.CustomUserDetails;
import com.FinanceControl.FinanceControl.service.ReportsService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.OffsetDateTime;
import java.time.YearMonth;
import java.time.ZoneOffset;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class ReportsServiceImpl implements ReportsService {

    private final TransactionRepository transactionRepository;
    private final UserRepository userRepository;

    private UUID getCurrentUserId() {
        return ((CustomUserDetails) SecurityContextHolder.getContext()
                .getAuthentication().getPrincipal()).getId();
    }

    private UserProfile getCurrentUser() {
        return userRepository.findById(getCurrentUserId())
                .orElseThrow(() -> new ResourceNotFoundException("User not found"));
    }

    @Override
    public MonthlySummaryResponse getSummary(String month) {
        UUID userId = getCurrentUserId();
        UserProfile user = getCurrentUser();
        YearMonth ym = (month != null && !month.isBlank()) ? YearMonth.parse(month) : YearMonth.now();
        return getSummaryForUser(userId, user, ym);
    }

    @Override
    public List<TrendDataPoint> getTrend(int months) {
        UUID userId = getCurrentUserId();
        UserProfile user = getCurrentUser();
        List<TrendDataPoint> trend = new ArrayList<>();
        YearMonth current = YearMonth.now();

        for (int i = months - 1; i >= 0; i--) {
            YearMonth ym = current.minusMonths(i);
            MonthlySummaryResponse summary = getSummaryForUser(userId, user, ym);
            trend.add(TrendDataPoint.builder()
                    .month(ym.toString())
                    .totalExpenses(summary.getTotalExpenses())
                    .totalIncome(summary.getTotalIncome())
                    .score(summary.getTotalScore())
                    .build());
        }
        return trend;
    }

    private MonthlySummaryResponse getSummaryForUser(UUID userId, UserProfile user, YearMonth ym) {
        OffsetDateTime from = ym.atDay(1).atStartOfDay().atOffset(ZoneOffset.UTC);
        OffsetDateTime to = from.plusMonths(1);

        BigDecimal income = user.getMonthlyIncome();
        int totalScore = 0;
        List<BucketSummary> buckets = new ArrayList<>();
        BigDecimal totalExpenses = BigDecimal.ZERO;

        record BucketDef(BudgetBucket bucket, BigDecimal pct) {}
        List<BucketDef> defs = List.of(
                new BucketDef(BudgetBucket.NEEDS, user.getNeedsPct()),
                new BucketDef(BudgetBucket.WANTS, user.getWantsPct()),
                new BucketDef(BudgetBucket.SAVE, user.getSavePct())
        );

        for (BucketDef def : defs) {
            BigDecimal used = transactionRepository.sumExpenseByBucketAndMonth(
                    userId, TransactionKind.EXPENSE, def.bucket(), from, to);
            if (used == null) used = BigDecimal.ZERO;

            BigDecimal limit = income.multiply(def.pct());
            BigDecimal remaining = limit.subtract(used);
            int bucketScore = 0;
            double ratio = 0.0;

            if (income.compareTo(BigDecimal.ZERO) > 0 && limit.compareTo(BigDecimal.ZERO) > 0) {
                ratio = used.divide(limit, 4, RoundingMode.HALF_UP).doubleValue();
                if (ratio <= 1.0) bucketScore = 33;
                else if (ratio <= 1.2) bucketScore = 15;
                else bucketScore = 0;
                totalScore += bucketScore;
            }

            totalExpenses = totalExpenses.add(used);
            buckets.add(BucketSummary.builder()
                    .bucket(def.bucket())
                    .limit(limit.setScale(2, RoundingMode.HALF_UP))
                    .used(used.setScale(2, RoundingMode.HALF_UP))
                    .remaining(remaining.setScale(2, RoundingMode.HALF_UP))
                    .ratio(ratio)
                    .score(bucketScore)
                    .build());
        }

        if (income.compareTo(BigDecimal.ZERO) == 0) totalScore = 0;
        totalScore = Math.min(100, totalScore);

        BigDecimal totalIncome = transactionRepository.sumIncomeByMonth(
                userId, TransactionKind.INCOME, from, to);

        return MonthlySummaryResponse.builder()
                .month(ym.toString())
                .monthlyIncome(income)
                .buckets(buckets)
                .totalScore(totalScore)
                .totalExpenses(totalExpenses.setScale(2, RoundingMode.HALF_UP))
                .totalIncome(totalIncome != null ? totalIncome.setScale(2, RoundingMode.HALF_UP) : BigDecimal.ZERO)
                .build();
    }
}
