package com.FinanceControl.FinanceControl.domain.repository;

import com.FinanceControl.FinanceControl.domain.entity.Wish;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import java.time.OffsetDateTime;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface WishRepository extends JpaRepository<Wish, UUID> {
    List<Wish> findByUserId(UUID userId);
    Optional<Wish> findByIdAndUserId(UUID id, UUID userId);

    @Query("SELECT w FROM Wish w WHERE w.userId = :userId AND w.updatedAt > :since")
    List<Wish> findUpdatedSince(@Param("userId") UUID userId, @Param("since") OffsetDateTime since);

    @Query(value = "SELECT id FROM wishes WHERE user_id = :userId AND deleted_at > :since", nativeQuery = true)
    List<UUID> findDeletedIdsSince(@Param("userId") UUID userId, @Param("since") OffsetDateTime since);

    @Modifying
    @Query("UPDATE Wish w SET w.syncedAt = :now WHERE w.id IN :ids AND w.userId = :userId")
    int markSynced(@Param("ids") List<UUID> ids, @Param("userId") UUID userId, @Param("now") OffsetDateTime now);
}
