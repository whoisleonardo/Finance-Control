package com.FinanceControl.FinanceControl.service;

import com.FinanceControl.FinanceControl.dto.account.*;
import java.util.List;
import java.util.UUID;

public interface AccountService {
    List<AccountResponse> getAll();
    AccountResponse getById(UUID id);
    AccountResponse create(AccountRequest req);
    AccountResponse update(UUID id, AccountRequest req);
    void delete(UUID id);
}
