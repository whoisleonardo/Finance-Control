package com.FinanceControl.FinanceControl.domain.repository;

import com.FinanceControl.FinanceControl.domain.entity.Category;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import java.time.OffsetDateTime;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface CategoryRepository extends JpaRepository<Category, UUID> {
    @Query("SELECT c FROM Category c WHERE c.userId IS NULL OR c.userId = :userId")
    List<Category> findAllForUser(UUID userId);

    Optional<Category> findByIdAndUserId(UUID id, UUID userId);

    @Query("SELECT c FROM Category c WHERE (c.userId IS NULL OR c.userId = :userId) AND c.updatedAt > :since")
    List<Category> findUpdatedSince(@Param("userId") UUID userId, @Param("since") OffsetDateTime since);
}
