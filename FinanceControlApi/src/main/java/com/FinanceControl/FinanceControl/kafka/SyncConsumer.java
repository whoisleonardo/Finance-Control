package com.FinanceControl.FinanceControl.kafka;

import lombok.extern.slf4j.Slf4j;
import org.springframework.kafka.annotation.KafkaListener;
import org.springframework.stereotype.Component;

@Component
@Slf4j
public class SyncConsumer {
    @KafkaListener(topics = "sync.push.completed", groupId = "finance-control")
    public void onPushCompleted(String message) {
        log.debug("sync.push.completed: {}", message);
        // stub: future WebSocket/APNs notification
    }

    @KafkaListener(topics = "sync.pull.requested", groupId = "finance-control")
    public void onPullRequested(String message) {
        log.debug("sync.pull.requested: {}", message);
        // stub: future analytics/logging
    }
}
