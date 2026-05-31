package com.FinanceControl.FinanceControl.mapper;

import com.FinanceControl.FinanceControl.domain.entity.InstallmentPlan;
import com.FinanceControl.FinanceControl.dto.installment.InstallmentPlanResponse;
import org.mapstruct.*;

@Mapper(componentModel = "spring")
public interface InstallmentMapper {
    @Mapping(target = "nextDueDate", expression = "java(p.getFirstDate().plusMonths(p.getPaidInstallments()))")
    InstallmentPlanResponse toDto(InstallmentPlan p);
}
