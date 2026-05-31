package com.FinanceControl.FinanceControl.service.impl;

import com.FinanceControl.FinanceControl.domain.entity.Transaction;
import com.FinanceControl.FinanceControl.domain.enums.*;
import com.FinanceControl.FinanceControl.domain.exception.*;
import com.FinanceControl.FinanceControl.domain.repository.*;
import com.FinanceControl.FinanceControl.dto.transaction.*;
import com.FinanceControl.FinanceControl.mapper.TransactionMapper;
import com.FinanceControl.FinanceControl.security.CustomUserDetails;
import com.FinanceControl.FinanceControl.service.TransactionService;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.*;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.math.BigDecimal;
import java.time.*;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class TransactionServiceImpl implements TransactionService {
    private final TransactionRepository transactionRepository;
    private final AccountRepository accountRepository;
    private final TransactionMapper transactionMapper;

    private UUID getCurrentUserId() {
        return ((CustomUserDetails) SecurityContextHolder.getContext().getAuthentication().getPrincipal()).getId();
    }

    @Override
    public Page<TransactionResponse> getAll(String month, String bucket, String kind, UUID accountId, Pageable pageable) {
        UUID userId = getCurrentUserId();
        OffsetDateTime monthStart = null, monthEnd = null;
        if (month != null && !month.isBlank()) {
            YearMonth ym = YearMonth.parse(month);
            monthStart = ym.atDay(1).atStartOfDay().atOffset(ZoneOffset.UTC);
            monthEnd = monthStart.plusMonths(1);
        }
        BudgetBucket bucketEnum = bucket != null ? BudgetBucket.valueOf(bucket.toUpperCase()) : null;
        TransactionKind kindEnum = kind != null ? TransactionKind.valueOf(kind.toUpperCase()) : null;
        return transactionRepository.findFiltered(userId, monthStart, monthEnd, bucketEnum, kindEnum, accountId, pageable)
            .map(transactionMapper::toDto);
    }

    @Override
    public TransactionResponse getById(UUID id) {
        UUID userId = getCurrentUserId();
        return transactionMapper.toDto(transactionRepository.findByIdAndUserId(id, userId)
            .orElseThrow(() -> new ResourceNotFoundException("Transaction not found")));
    }

    @Override
    @Transactional
    public TransactionResponse create(TransactionRequest req) {
        UUID userId = getCurrentUserId();
        Transaction t = Transaction.builder()
            .userId(userId).title(req.getTitle()).amount(req.getAmount())
            .kind(req.getKind()).bucket(req.getBucket())
            .categoryId(req.getCategoryId()).accountId(req.getAccountId())
            .date(req.getDate()).note(req.getNote())
            .isPaid(req.isPaid()).isRecurring(req.isRecurring())
            .build();
        t = transactionRepository.save(t);
        updateAccountBalance(req.getAccountId(), userId, req.getKind(), req.getAmount());
        return transactionMapper.toDto(t);
    }

    @Override
    @Transactional
    public TransactionResponse update(UUID id, TransactionRequest req) {
        UUID userId = getCurrentUserId();
        Transaction t = transactionRepository.findByIdAndUserId(id, userId)
            .orElseThrow(() -> new ResourceNotFoundException("Transaction not found"));
        // Reverse old balance effect, apply new
        reverseAccountBalance(t.getAccountId(), userId, t.getKind(), t.getAmount());
        t.setTitle(req.getTitle()); t.setAmount(req.getAmount());
        t.setKind(req.getKind()); t.setBucket(req.getBucket());
        t.setCategoryId(req.getCategoryId()); t.setAccountId(req.getAccountId());
        t.setDate(req.getDate()); t.setNote(req.getNote());
        t.setPaid(req.isPaid()); t.setRecurring(req.isRecurring());
        t = transactionRepository.save(t);
        updateAccountBalance(req.getAccountId(), userId, req.getKind(), req.getAmount());
        return transactionMapper.toDto(t);
    }

    @Override
    @Transactional
    public void delete(UUID id) {
        UUID userId = getCurrentUserId();
        Transaction t = transactionRepository.findByIdAndUserId(id, userId)
            .orElseThrow(() -> new ResourceNotFoundException("Transaction not found"));
        reverseAccountBalance(t.getAccountId(), userId, t.getKind(), t.getAmount());
        t.setDeletedAt(OffsetDateTime.now());
        transactionRepository.save(t);
    }

    private void updateAccountBalance(UUID accountId, UUID userId, TransactionKind kind, BigDecimal amount) {
        if (accountId == null) return;
        accountRepository.findByIdAndUserId(accountId, userId).ifPresent(acc -> {
            if (kind == TransactionKind.INCOME) acc.setBalance(acc.getBalance().add(amount));
            else if (kind == TransactionKind.EXPENSE || kind == TransactionKind.TRANSFER) acc.setBalance(acc.getBalance().subtract(amount));
            accountRepository.save(acc);
        });
    }

    private void reverseAccountBalance(UUID accountId, UUID userId, TransactionKind kind, BigDecimal amount) {
        if (accountId == null) return;
        accountRepository.findByIdAndUserId(accountId, userId).ifPresent(acc -> {
            if (kind == TransactionKind.INCOME) acc.setBalance(acc.getBalance().subtract(amount));
            else if (kind == TransactionKind.EXPENSE || kind == TransactionKind.TRANSFER) acc.setBalance(acc.getBalance().add(amount));
            accountRepository.save(acc);
        });
    }
}
