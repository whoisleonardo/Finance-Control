package com.FinanceControl.FinanceControl.domain.entity;

import jakarta.persistence.*;
import lombok.*;
import org.hibernate.annotations.SQLRestriction;
import java.math.BigDecimal;

@Entity
@Table(name = "users")
@SQLRestriction("deleted_at IS NULL")
@Getter @Setter @NoArgsConstructor @AllArgsConstructor @Builder
public class UserProfile extends BaseEntity {
    @Column(nullable = false, unique = true)
    private String email;

    @Column(name = "password_hash", nullable = false)
    private String passwordHash;

    @Column(name = "user_name")
    private String userName;

    @Column(name = "monthly_income", nullable = false, precision = 19, scale = 2)
    @Builder.Default
    private BigDecimal monthlyIncome = BigDecimal.ZERO;

    @Column(name = "needs_pct", nullable = false, precision = 5, scale = 4)
    @Builder.Default
    private BigDecimal needsPct = new BigDecimal("0.5000");

    @Column(name = "wants_pct", nullable = false, precision = 5, scale = 4)
    @Builder.Default
    private BigDecimal wantsPct = new BigDecimal("0.3000");

    @Column(name = "save_pct", nullable = false, precision = 5, scale = 4)
    @Builder.Default
    private BigDecimal savePct = new BigDecimal("0.2000");
}
