package com.FinanceControl.FinanceControl.domain.entity;

import com.FinanceControl.FinanceControl.domain.enums.BudgetBucket;
import jakarta.persistence.*;
import lombok.*;
import org.hibernate.annotations.SQLRestriction;
import java.util.UUID;

@Entity
@Table(name = "categories")
@SQLRestriction("deleted_at IS NULL")
@Getter @Setter @NoArgsConstructor @AllArgsConstructor @Builder
public class Category extends BaseEntity {
    @Column(nullable = false)
    private String name;

    @Column(name = "sf_symbol", nullable = false)
    private String sfSymbol;

    @Enumerated(EnumType.STRING)
    @Column(name = "default_bucket", nullable = false)
    private BudgetBucket defaultBucket;

    @Column(name = "color_hex", nullable = false)
    private String colorHex;

    @Column(name = "user_id")
    private UUID userId; // NULL = global
}
