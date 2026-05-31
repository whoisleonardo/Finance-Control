package com.FinanceControl.FinanceControl.domain.repository;

import com.FinanceControl.FinanceControl.domain.entity.InstallmentPlan;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import java.time.OffsetDateTime;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface InstallmentPlanRepository extends JpaRepository<InstallmentPlan, UUID> {
    @Query("SELECT p FROM InstallmentPlan p WHERE p.userId = :userId AND p.paidInstallments < p.totalInstallments")
    List<InstallmentPlan> findActiveByUserId(UUID userId);

    Optional<InstallmentPlan> findByIdAndUserId(UUID id, UUID userId);

    @Query("SELECT p FROM InstallmentPlan p WHERE p.userId = :userId AND p.updatedAt > :since")
    List<InstallmentPlan> findUpdatedSince(@Param("userId") UUID userId, @Param("since") OffsetDateTime since);
}
