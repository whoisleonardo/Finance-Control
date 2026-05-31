package com.FinanceControl.FinanceControl.service.impl;

import com.FinanceControl.FinanceControl.domain.entity.Category;
import com.FinanceControl.FinanceControl.domain.exception.*;
import com.FinanceControl.FinanceControl.domain.repository.CategoryRepository;
import com.FinanceControl.FinanceControl.dto.category.*;
import com.FinanceControl.FinanceControl.mapper.CategoryMapper;
import com.FinanceControl.FinanceControl.security.CustomUserDetails;
import com.FinanceControl.FinanceControl.service.CategoryService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.time.OffsetDateTime;
import java.util.List;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class CategoryServiceImpl implements CategoryService {
    private final CategoryRepository categoryRepository;
    private final CategoryMapper categoryMapper;

    private UUID getCurrentUserId() {
        return ((CustomUserDetails) SecurityContextHolder.getContext().getAuthentication().getPrincipal()).getId();
    }

    @Override
    public List<CategoryResponse> getAll() {
        return categoryRepository.findAllForUser(getCurrentUserId()).stream()
            .map(categoryMapper::toDto).toList();
    }

    @Override
    @Transactional
    public CategoryResponse create(CategoryRequest req) {
        UUID userId = getCurrentUserId();
        Category c = Category.builder()
            .name(req.getName()).sfSymbol(req.getSfSymbol())
            .defaultBucket(req.getDefaultBucket()).colorHex(req.getColorHex())
            .userId(userId).build();
        return categoryMapper.toDto(categoryRepository.save(c));
    }

    @Override
    @Transactional
    public CategoryResponse update(UUID id, CategoryRequest req) {
        UUID userId = getCurrentUserId();
        Category c = categoryRepository.findByIdAndUserId(id, userId)
            .orElseThrow(() -> new ResourceNotFoundException("Category not found"));
        c.setName(req.getName()); c.setSfSymbol(req.getSfSymbol());
        c.setDefaultBucket(req.getDefaultBucket()); c.setColorHex(req.getColorHex());
        return categoryMapper.toDto(categoryRepository.save(c));
    }

    @Override
    @Transactional
    public void delete(UUID id) {
        UUID userId = getCurrentUserId();
        Category c = categoryRepository.findByIdAndUserId(id, userId)
            .orElseThrow(() -> new ResourceNotFoundException("Category not found"));
        c.setDeletedAt(OffsetDateTime.now());
        categoryRepository.save(c);
    }
}
