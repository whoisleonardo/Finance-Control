package com.FinanceControl.FinanceControl.service;

import com.FinanceControl.FinanceControl.dto.category.*;
import java.util.List;
import java.util.UUID;

public interface CategoryService {
    List<CategoryResponse> getAll();
    CategoryResponse create(CategoryRequest req);
    CategoryResponse update(UUID id, CategoryRequest req);
    void delete(UUID id);
}
