package com.FinanceControl.FinanceControl.domain.entity;

import com.FinanceControl.FinanceControl.domain.enums.BudgetBucket;
import com.FinanceControl.FinanceControl.domain.enums.TransactionKind;
import jakarta.persistence.*;
import lombok.*;
import org.hibernate.annotations.SQLRestriction;
import java.math.BigDecimal;
import java.time.OffsetDateTime;
import java.util.UUID;

@Entity
@Table(name = "transactions")
@SQLRestriction("deleted_at IS NULL")
@Getter @Setter @NoArgsConstructor @AllArgsConstructor @Builder
public class Transaction extends BaseEntity {
    @Column(name = "user_id", nullable = false)
    private UUID userId;

    @Column(nullable = false)
    private String title;

    @Column(nullable = false, precision = 19, scale = 2)
    private BigDecimal amount;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private TransactionKind kind;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private BudgetBucket bucket;

    @Column(name = "category_id")
    private UUID categoryId;

    @Column(name = "account_id")
    private UUID accountId;

    @Column(nullable = false)
    private OffsetDateTime date;

    @Column
    private String note;

    @Column(name = "installment_plan_id")
    private UUID installmentPlanId;

    @Column(name = "installment_index")
    private Integer installmentIndex;

    @Column(name = "is_paid", nullable = false)
    @Builder.Default
    private boolean isPaid = true;

    @Column(name = "is_recurring", nullable = false)
    @Builder.Default
    private boolean isRecurring = false;

    @Column(name = "synced_at")
    private OffsetDateTime syncedAt;
}
