package com.FinanceControl.FinanceControl.service;

import com.FinanceControl.FinanceControl.dto.installment.*;
import java.util.List;
import java.util.UUID;

public interface InstallmentService {
    InstallmentPlanResponse create(InstallmentCreateRequest req);
    List<InstallmentPlanResponse> getActive();
    InstallmentPlanResponse getById(UUID id);
    void delete(UUID id);
}
