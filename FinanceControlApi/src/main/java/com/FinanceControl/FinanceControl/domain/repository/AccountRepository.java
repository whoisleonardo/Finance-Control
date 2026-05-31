package com.FinanceControl.FinanceControl.domain.repository;

import com.FinanceControl.FinanceControl.domain.entity.Account;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import java.time.OffsetDateTime;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface AccountRepository extends JpaRepository<Account, UUID> {
    List<Account> findByUserId(UUID userId);
    Optional<Account> findByIdAndUserId(UUID id, UUID userId);

    @Modifying
    @Query("UPDATE Account a SET a.isDefault = false WHERE a.userId = :userId AND a.id <> :excludeId")
    void clearDefaultForUser(@Param("userId") UUID userId, @Param("excludeId") UUID excludeId);

    @Query("SELECT a FROM Account a WHERE a.userId = :userId AND a.updatedAt > :since")
    List<Account> findUpdatedSince(@Param("userId") UUID userId, @Param("since") OffsetDateTime since);

    @Query(value = "SELECT id FROM accounts WHERE user_id = :userId AND deleted_at > :since", nativeQuery = true)
    List<UUID> findDeletedIdsSince(@Param("userId") UUID userId, @Param("since") OffsetDateTime since);
}
