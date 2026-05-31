package com.FinanceControl.FinanceControl.service.impl;

import com.FinanceControl.FinanceControl.domain.entity.*;
import com.FinanceControl.FinanceControl.domain.enums.*;
import com.FinanceControl.FinanceControl.domain.exception.*;
import com.FinanceControl.FinanceControl.domain.repository.*;
import com.FinanceControl.FinanceControl.dto.installment.*;
import com.FinanceControl.FinanceControl.mapper.InstallmentMapper;
import com.FinanceControl.FinanceControl.security.CustomUserDetails;
import com.FinanceControl.FinanceControl.service.InstallmentService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.OffsetDateTime;
import java.util.*;

@Service
@RequiredArgsConstructor
public class InstallmentServiceImpl implements InstallmentService {
    private final InstallmentPlanRepository installmentPlanRepository;
    private final TransactionRepository transactionRepository;
    private final InstallmentMapper installmentMapper;

    private UUID getCurrentUserId() {
        return ((CustomUserDetails) SecurityContextHolder.getContext().getAuthentication().getPrincipal()).getId();
    }

    @Override
    @Transactional
    public InstallmentPlanResponse create(InstallmentCreateRequest req) {
        UUID userId = getCurrentUserId();
        int n = req.getTotalInstallments();
        BigDecimal monthly = req.getTotalAmount().divide(BigDecimal.valueOf(n), 2, RoundingMode.HALF_UP);

        InstallmentPlan plan = InstallmentPlan.builder()
            .userId(userId).title(req.getTitle())
            .totalAmount(req.getTotalAmount()).monthlyAmount(monthly)
            .totalInstallments(n).paidInstallments(0)
            .categoryId(req.getCategoryId()).firstDate(req.getStartDate())
            .build();
        plan = installmentPlanRepository.save(plan);

        List<Transaction> txns = new ArrayList<>();
        for (int i = 1; i <= n; i++) {
            BigDecimal amt = (i < n) ? monthly :
                req.getTotalAmount().subtract(monthly.multiply(BigDecimal.valueOf(n - 1)));
            txns.add(Transaction.builder()
                .userId(userId)
                .title(req.getTitle() + " " + i + "/" + n)
                .amount(amt).kind(TransactionKind.EXPENSE).bucket(req.getBucket())
                .categoryId(req.getCategoryId()).accountId(req.getAccountId())
                .date(req.getStartDate().plusMonths(i - 1))
                .installmentPlanId(plan.getId()).installmentIndex(i)
                .isPaid(i == 1).isRecurring(false)
                .build());
        }
        transactionRepository.saveAll(txns);

        return installmentMapper.toDto(plan);
    }

    @Override
    public List<InstallmentPlanResponse> getActive() {
        return installmentPlanRepository.findActiveByUserId(getCurrentUserId())
            .stream().map(installmentMapper::toDto).toList();
    }

    @Override
    public InstallmentPlanResponse getById(UUID id) {
        return installmentMapper.toDto(
            installmentPlanRepository.findByIdAndUserId(id, getCurrentUserId())
                .orElseThrow(() -> new ResourceNotFoundException("Installment plan not found")));
    }

    @Override
    @Transactional
    public void delete(UUID id) {
        UUID userId = getCurrentUserId();
        InstallmentPlan plan = installmentPlanRepository.findByIdAndUserId(id, userId)
            .orElseThrow(() -> new ResourceNotFoundException("Installment plan not found"));
        OffsetDateTime now = OffsetDateTime.now();
        plan.setDeletedAt(now);
        installmentPlanRepository.save(plan);
        // Soft-delete future unpaid transactions
        transactionRepository.findByInstallmentPlanIdAndUserId(plan.getId(), userId)
            .stream().filter(t -> !t.isPaid()).forEach(t -> {
                t.setDeletedAt(now);
                transactionRepository.save(t);
            });
    }
}
