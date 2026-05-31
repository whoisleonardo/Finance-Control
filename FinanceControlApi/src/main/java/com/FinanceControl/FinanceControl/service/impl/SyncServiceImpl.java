package com.FinanceControl.FinanceControl.service.impl;

import com.FinanceControl.FinanceControl.domain.repository.AccountRepository;
import com.FinanceControl.FinanceControl.domain.repository.CategoryRepository;
import com.FinanceControl.FinanceControl.domain.repository.InstallmentPlanRepository;
import com.FinanceControl.FinanceControl.domain.repository.TransactionRepository;
import com.FinanceControl.FinanceControl.domain.repository.WishRepository;
import com.FinanceControl.FinanceControl.dto.sync.PullResponse;
import com.FinanceControl.FinanceControl.dto.sync.PushRequest;
import com.FinanceControl.FinanceControl.dto.sync.PushResponse;
import com.FinanceControl.FinanceControl.mapper.AccountMapper;
import com.FinanceControl.FinanceControl.mapper.CategoryMapper;
import com.FinanceControl.FinanceControl.mapper.InstallmentMapper;
import com.FinanceControl.FinanceControl.mapper.TransactionMapper;
import com.FinanceControl.FinanceControl.mapper.WishMapper;
import com.FinanceControl.FinanceControl.security.CustomUserDetails;
import com.FinanceControl.FinanceControl.service.SyncService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.OffsetDateTime;
import java.util.List;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class SyncServiceImpl implements SyncService {
    private final TransactionRepository transactionRepository;
    private final WishRepository wishRepository;
    private final AccountRepository accountRepository;
    private final CategoryRepository categoryRepository;
    private final InstallmentPlanRepository installmentPlanRepository;
    private final TransactionMapper transactionMapper;
    private final WishMapper wishMapper;
    private final AccountMapper accountMapper;
    private final CategoryMapper categoryMapper;
    private final InstallmentMapper installmentMapper;

    private UUID getCurrentUserId() {
        return ((CustomUserDetails) SecurityContextHolder.getContext().getAuthentication().getPrincipal()).getId();
    }

    @Override
    @Transactional
    public PushResponse push(PushRequest request) {
        UUID userId = getCurrentUserId();
        OffsetDateTime now = OffsetDateTime.now();
        int txnCount = 0, wishCount = 0;

        List<UUID> txnIds = request.getTransactionIds();
        if (txnIds != null && !txnIds.isEmpty()) {
            txnCount = transactionRepository.markSynced(txnIds, userId, now);
        }

        List<UUID> wishIds = request.getWishIds();
        if (wishIds != null && !wishIds.isEmpty()) {
            wishCount = wishRepository.markSynced(wishIds, userId, now);
        }

        return PushResponse.builder()
                .syncedTransactions(txnCount)
                .syncedWishes(wishCount)
                .syncedAt(now)
                .build();
    }

    @Override
    @Transactional(readOnly = true)
    public PullResponse pull(OffsetDateTime since) {
        UUID userId = getCurrentUserId();
        if (since == null) since = OffsetDateTime.parse("2000-01-01T00:00:00Z");

        var accounts = accountRepository.findUpdatedSince(userId, since)
                .stream().map(accountMapper::toDto).toList();
        var categories = categoryRepository.findUpdatedSince(userId, since)
                .stream().map(categoryMapper::toDto).toList();
        var transactions = transactionRepository.findUpdatedSince(userId, since)
                .stream().map(transactionMapper::toDto).toList();
        var plans = installmentPlanRepository.findUpdatedSince(userId, since)
                .stream().map(installmentMapper::toDto).toList();
        var wishes = wishRepository.findUpdatedSince(userId, since)
                .stream().map(wishMapper::toDto).toList();

        List<UUID> deletedAccounts = accountRepository.findDeletedIdsSince(userId, since);
        List<UUID> deletedTransactions = transactionRepository.findDeletedIdsSince(userId, since);
        List<UUID> deletedWishes = wishRepository.findDeletedIdsSince(userId, since);

        OffsetDateTime lastSyncAt = OffsetDateTime.now();

        return PullResponse.builder()
                .accounts(accounts)
                .categories(categories)
                .transactions(transactions)
                .installmentPlans(plans)
                .wishes(wishes)
                .deletedAccountIds(deletedAccounts)
                .deletedTransactionIds(deletedTransactions)
                .deletedWishIds(deletedWishes)
                .lastSyncAt(lastSyncAt)
                .build();
    }
}
