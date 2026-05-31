package com.FinanceControl.FinanceControl.service;

import com.FinanceControl.FinanceControl.dto.transaction.*;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import java.util.UUID;

public interface TransactionService {
    Page<TransactionResponse> getAll(String month, String bucket, String kind, UUID accountId, Pageable pageable);
    TransactionResponse getById(UUID id);
    TransactionResponse create(TransactionRequest req);
    TransactionResponse update(UUID id, TransactionRequest req);
    void delete(UUID id);
}
