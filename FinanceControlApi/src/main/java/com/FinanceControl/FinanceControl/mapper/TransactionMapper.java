package com.FinanceControl.FinanceControl.mapper;

import com.FinanceControl.FinanceControl.domain.entity.Transaction;
import com.FinanceControl.FinanceControl.dto.transaction.TransactionResponse;
import org.mapstruct.Mapper;

@Mapper(componentModel = "spring")
public interface TransactionMapper {
    TransactionResponse toDto(Transaction t);
}
