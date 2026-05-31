package com.FinanceControl.FinanceControl.domain.entity;

import jakarta.persistence.*;
import lombok.*;
import org.hibernate.annotations.SQLRestriction;
import java.math.BigDecimal;
import java.time.OffsetDateTime;
import java.util.UUID;

@Entity
@Table(name = "installment_plans")
@SQLRestriction("deleted_at IS NULL")
@Getter @Setter @NoArgsConstructor @AllArgsConstructor @Builder
public class InstallmentPlan extends BaseEntity {
    @Column(name = "user_id", nullable = false) private UUID userId;
    @Column(nullable = false) private String title;
    @Column(name = "total_amount", nullable = false, precision = 19, scale = 2) private BigDecimal totalAmount;
    @Column(name = "monthly_amount", nullable = false, precision = 19, scale = 2) private BigDecimal monthlyAmount;
    @Column(name = "total_installments", nullable = false) private int totalInstallments;
    @Column(name = "paid_installments", nullable = false) @Builder.Default private int paidInstallments = 0;
    @Column(name = "category_id") private UUID categoryId;
    @Column(name = "first_date", nullable = false) private OffsetDateTime firstDate;
}
