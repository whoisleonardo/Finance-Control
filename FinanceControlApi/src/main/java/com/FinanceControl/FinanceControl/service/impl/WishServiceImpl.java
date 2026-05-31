package com.FinanceControl.FinanceControl.service.impl;

import com.FinanceControl.FinanceControl.domain.entity.Wish;
import com.FinanceControl.FinanceControl.domain.enums.SavingPace;
import com.FinanceControl.FinanceControl.domain.exception.*;
import com.FinanceControl.FinanceControl.domain.repository.WishRepository;
import com.FinanceControl.FinanceControl.dto.wish.*;
import com.FinanceControl.FinanceControl.mapper.WishMapper;
import com.FinanceControl.FinanceControl.security.CustomUserDetails;
import com.FinanceControl.FinanceControl.service.WishService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.math.BigDecimal;
import java.time.OffsetDateTime;
import java.util.List;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class WishServiceImpl implements WishService {
    private final WishRepository wishRepository;
    private final WishMapper wishMapper;

    private UUID getCurrentUserId() {
        return ((CustomUserDetails) SecurityContextHolder.getContext().getAuthentication().getPrincipal()).getId();
    }

    @Override
    public List<WishResponse> getAll() {
        return wishRepository.findByUserId(getCurrentUserId()).stream()
            .map(wishMapper::toDto).toList();
    }

    @Override
    public WishResponse getById(UUID id) {
        UUID userId = getCurrentUserId();
        return wishMapper.toDto(wishRepository.findByIdAndUserId(id, userId)
            .orElseThrow(() -> new ResourceNotFoundException("Wish not found")));
    }

    @Override
    @Transactional
    public WishResponse create(WishRequest req) {
        UUID userId = getCurrentUserId();
        Wish w = Wish.builder()
            .userId(userId).title(req.getTitle()).value(req.getValue())
            .saved(BigDecimal.ZERO).categoryId(req.getCategoryId())
            .paceRaw(req.getPaceRaw() != null ? req.getPaceRaw() : SavingPace.BALANCED)
            .build();
        return wishMapper.toDto(wishRepository.save(w));
    }

    @Override
    @Transactional
    public WishResponse update(UUID id, WishRequest req) {
        UUID userId = getCurrentUserId();
        Wish w = wishRepository.findByIdAndUserId(id, userId)
            .orElseThrow(() -> new ResourceNotFoundException("Wish not found"));
        w.setTitle(req.getTitle());
        w.setValue(req.getValue());
        w.setCategoryId(req.getCategoryId());
        if (req.getPaceRaw() != null) w.setPaceRaw(req.getPaceRaw());
        return wishMapper.toDto(wishRepository.save(w));
    }

    @Override
    @Transactional
    public WishResponse deposit(UUID id, DepositRequest req) {
        UUID userId = getCurrentUserId();
        Wish w = wishRepository.findByIdAndUserId(id, userId)
            .orElseThrow(() -> new ResourceNotFoundException("Wish not found"));
        BigDecimal newSaved = w.getSaved().add(req.getAmount());
        if (newSaved.compareTo(w.getValue()) > 0) {
            throw new BusinessException("Deposit exceeds wish target value");
        }
        w.setSaved(newSaved);
        return wishMapper.toDto(wishRepository.save(w));
    }

    @Override
    @Transactional
    public void delete(UUID id) {
        UUID userId = getCurrentUserId();
        Wish w = wishRepository.findByIdAndUserId(id, userId)
            .orElseThrow(() -> new ResourceNotFoundException("Wish not found"));
        w.setDeletedAt(OffsetDateTime.now());
        wishRepository.save(w);
    }
}
