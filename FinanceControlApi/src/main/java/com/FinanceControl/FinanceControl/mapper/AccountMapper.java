package com.FinanceControl.FinanceControl.mapper;

import com.FinanceControl.FinanceControl.domain.entity.Account;
import com.FinanceControl.FinanceControl.dto.account.AccountResponse;
import org.mapstruct.Mapper;

@Mapper(componentModel = "spring")
public interface AccountMapper {
    AccountResponse toDto(Account a);
}
