package com.FinanceControl.FinanceControl.dto.sync;

import com.FinanceControl.FinanceControl.dto.account.AccountResponse;
import com.FinanceControl.FinanceControl.dto.category.CategoryResponse;
import com.FinanceControl.FinanceControl.dto.installment.InstallmentPlanResponse;
import com.FinanceControl.FinanceControl.dto.transaction.TransactionResponse;
import com.FinanceControl.FinanceControl.dto.wish.WishResponse;
import lombok.Builder;
import lombok.Data;

import java.time.OffsetDateTime;
import java.util.List;
import java.util.UUID;

@Data
@Builder
public class PullResponse {
    private List<AccountResponse> accounts;
    private List<CategoryResponse> categories;
    private List<TransactionResponse> transactions;
    private List<InstallmentPlanResponse> installmentPlans;
    private List<WishResponse> wishes;
    // IDs of soft-deleted records since 'since'
    private List<UUID> deletedAccountIds;
    private List<UUID> deletedTransactionIds;
    private List<UUID> deletedWishIds;
    private OffsetDateTime lastSyncAt;
}
