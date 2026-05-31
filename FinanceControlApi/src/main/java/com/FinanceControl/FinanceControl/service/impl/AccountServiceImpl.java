package com.FinanceControl.FinanceControl.service.impl;

import com.FinanceControl.FinanceControl.domain.entity.Account;
import com.FinanceControl.FinanceControl.domain.exception.*;
import com.FinanceControl.FinanceControl.domain.repository.AccountRepository;
import com.FinanceControl.FinanceControl.dto.account.*;
import com.FinanceControl.FinanceControl.mapper.AccountMapper;
import com.FinanceControl.FinanceControl.security.CustomUserDetails;
import com.FinanceControl.FinanceControl.service.AccountService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.math.BigDecimal;
import java.time.OffsetDateTime;
import java.util.List;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class AccountServiceImpl implements AccountService {
    private final AccountRepository accountRepository;
    private final AccountMapper accountMapper;

    private UUID getCurrentUserId() {
        return ((CustomUserDetails) SecurityContextHolder.getContext().getAuthentication().getPrincipal()).getId();
    }

    @Override
    public List<AccountResponse> getAll() {
        return accountRepository.findByUserId(getCurrentUserId()).stream()
            .map(accountMapper::toDto).toList();
    }

    @Override
    public AccountResponse getById(UUID id) {
        UUID userId = getCurrentUserId();
        return accountMapper.toDto(accountRepository.findByIdAndUserId(id, userId)
            .orElseThrow(() -> new ResourceNotFoundException("Account not found")));
    }

    @Override
    @Transactional
    public AccountResponse create(AccountRequest req) {
        UUID userId = getCurrentUserId();
        Account a = Account.builder()
            .userId(userId).name(req.getName()).type(req.getType())
            .balance(req.getBalance() != null ? req.getBalance() : BigDecimal.ZERO)
            .currency(req.getCurrency() != null ? req.getCurrency() : "BRL")
            .isDefault(req.isDefault())
            .build();
        a = accountRepository.save(a);
        if (a.isDefault()) {
            accountRepository.clearDefaultForUser(userId, a.getId());
        }
        return accountMapper.toDto(a);
    }

    @Override
    @Transactional
    public AccountResponse update(UUID id, AccountRequest req) {
        UUID userId = getCurrentUserId();
        Account a = accountRepository.findByIdAndUserId(id, userId)
            .orElseThrow(() -> new ResourceNotFoundException("Account not found"));
        a.setName(req.getName());
        a.setType(req.getType());
        if (req.getBalance() != null) a.setBalance(req.getBalance());
        if (req.getCurrency() != null) a.setCurrency(req.getCurrency());
        a.setDefault(req.isDefault());
        a = accountRepository.save(a);
        if (a.isDefault()) {
            accountRepository.clearDefaultForUser(userId, a.getId());
        }
        return accountMapper.toDto(a);
    }

    @Override
    @Transactional
    public void delete(UUID id) {
        UUID userId = getCurrentUserId();
        Account a = accountRepository.findByIdAndUserId(id, userId)
            .orElseThrow(() -> new ResourceNotFoundException("Account not found"));
        a.setDeletedAt(OffsetDateTime.now());
        accountRepository.save(a);
    }
}
