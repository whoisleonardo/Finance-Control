package com.FinanceControl.FinanceControl.service;

import com.FinanceControl.FinanceControl.dto.sync.PullResponse;
import com.FinanceControl.FinanceControl.dto.sync.PushRequest;
import com.FinanceControl.FinanceControl.dto.sync.PushResponse;

import java.time.OffsetDateTime;

public interface SyncService {
    PushResponse push(PushRequest request);

    PullResponse pull(OffsetDateTime since);
}
