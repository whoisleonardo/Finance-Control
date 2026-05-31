package com.FinanceControl.FinanceControl.mapper;

import com.FinanceControl.FinanceControl.domain.entity.Category;
import com.FinanceControl.FinanceControl.dto.category.CategoryResponse;
import org.mapstruct.*;

@Mapper(componentModel = "spring")
public interface CategoryMapper {
    @Mapping(target = "global", expression = "java(c.getUserId() == null)")
    CategoryResponse toDto(Category c);
}
