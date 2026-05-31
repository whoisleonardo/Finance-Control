package com.FinanceControl.FinanceControl.mapper;

import com.FinanceControl.FinanceControl.domain.entity.Wish;
import com.FinanceControl.FinanceControl.dto.wish.WishResponse;
import org.mapstruct.Mapper;

@Mapper(componentModel = "spring")
public interface WishMapper {
    WishResponse toDto(Wish w);
}
