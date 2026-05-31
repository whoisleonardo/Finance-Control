package com.FinanceControl.FinanceControl.domain.entity;

import com.FinanceControl.FinanceControl.domain.enums.SavingPace;
import jakarta.persistence.*;
import lombok.*;
import org.hibernate.annotations.SQLRestriction;
import java.math.BigDecimal;
import java.time.OffsetDateTime;
import java.util.UUID;

@Entity
@Table(name = "wishes")
@SQLRestriction("deleted_at IS NULL")
@Getter @Setter @NoArgsConstructor @AllArgsConstructor @Builder
public class Wish extends BaseEntity {
    @Column(name = "user_id", nullable = false) private UUID userId;
    @Column(nullable = false) private String title;
    @Column(nullable = false, precision = 19, scale = 2) private BigDecimal value;
    @Column(nullable = false, precision = 19, scale = 2) @Builder.Default private BigDecimal saved = BigDecimal.ZERO;
    @Column(name = "category_id") private UUID categoryId;
    @Enumerated(EnumType.STRING)
    @Column(name = "pace_raw", nullable = false) @Builder.Default private SavingPace paceRaw = SavingPace.BALANCED;
    @Column(name = "synced_at") private OffsetDateTime syncedAt;
}
