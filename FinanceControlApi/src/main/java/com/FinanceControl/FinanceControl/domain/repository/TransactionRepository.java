package com.FinanceControl.FinanceControl.domain.repository;

import com.FinanceControl.FinanceControl.domain.entity.Transaction;
import com.FinanceControl.FinanceControl.domain.enums.BudgetBucket;
import com.FinanceControl.FinanceControl.domain.enums.TransactionKind;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import java.time.OffsetDateTime;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface TransactionRepository extends JpaRepository<Transaction, UUID> {
    Optional<Transaction> findByIdAndUserId(UUID id, UUID userId);

    @Query("""
        SELECT t FROM Transaction t WHERE t.userId = :userId
          AND (:monthStart IS NULL OR t.date >= :monthStart)
          AND (:monthEnd IS NULL OR t.date < :monthEnd)
          AND (:bucket IS NULL OR t.bucket = :bucket)
          AND (:kind IS NULL OR t.kind = :kind)
          AND (:accountId IS NULL OR t.accountId = :accountId)
        ORDER BY t.date DESC
        """)
    Page<Transaction> findFiltered(@Param("userId") UUID userId,
                                   @Param("monthStart") OffsetDateTime monthStart,
                                   @Param("monthEnd") OffsetDateTime monthEnd,
                                   @Param("bucket") BudgetBucket bucket,
                                   @Param("kind") TransactionKind kind,
                                   @Param("accountId") UUID accountId,
                                   Pageable pageable);

    List<Transaction> findByInstallmentPlanIdAndUserId(UUID planId, UUID userId);

    @Query("SELECT SUM(t.amount) FROM Transaction t WHERE t.userId = :userId AND t.kind = :expenseKind AND t.bucket = :bucket AND t.date >= :from AND t.date < :to")
    java.math.BigDecimal sumExpenseByBucketAndMonth(@Param("userId") UUID userId,
                                                    @Param("expenseKind") TransactionKind expenseKind,
                                                    @Param("bucket") BudgetBucket bucket,
                                                    @Param("from") OffsetDateTime from,
                                                    @Param("to") OffsetDateTime to);

    @Query("SELECT SUM(t.amount) FROM Transaction t WHERE t.userId = :userId AND t.kind = :kind AND t.date >= :from AND t.date < :to")
    java.math.BigDecimal sumIncomeByMonth(@Param("userId") UUID userId,
                                          @Param("kind") TransactionKind kind,
                                          @Param("from") OffsetDateTime from,
                                          @Param("to") OffsetDateTime to);

    @Query("SELECT t FROM Transaction t WHERE t.userId = :userId AND t.updatedAt > :since")
    List<Transaction> findUpdatedSince(@Param("userId") UUID userId, @Param("since") OffsetDateTime since);

    @Query(value = "SELECT id FROM transactions WHERE user_id = :userId AND deleted_at > :since", nativeQuery = true)
    List<UUID> findDeletedIdsSince(@Param("userId") UUID userId, @Param("since") OffsetDateTime since);

    @Modifying
    @Query("UPDATE Transaction t SET t.syncedAt = :now WHERE t.id IN :ids AND t.userId = :userId")
    int markSynced(@Param("ids") List<UUID> ids, @Param("userId") UUID userId, @Param("now") OffsetDateTime now);
}
