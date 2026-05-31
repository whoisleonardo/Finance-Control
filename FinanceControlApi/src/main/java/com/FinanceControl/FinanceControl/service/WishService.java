package com.FinanceControl.FinanceControl.service;

import com.FinanceControl.FinanceControl.dto.wish.*;
import java.util.List;
import java.util.UUID;

public interface WishService {
    List<WishResponse> getAll();
    WishResponse getById(UUID id);
    WishResponse create(WishRequest req);
    WishResponse update(UUID id, WishRequest req);
    WishResponse deposit(UUID id, DepositRequest req);
    void delete(UUID id);
}
