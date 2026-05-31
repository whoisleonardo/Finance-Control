package com.FinanceControl.FinanceControl.kafka;

import tools.jackson.databind.ObjectMapper;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.kafka.core.KafkaTemplate;
import org.springframework.stereotype.Component;

import java.time.OffsetDateTime;
import java.util.Map;
import java.util.UUID;

@Component
@ConditionalOnProperty(name = "app.kafka.enabled", havingValue = "true", matchIfMissing = true)
@RequiredArgsConstructor
@Slf4j
public class SyncProducer {
    private final KafkaTemplate<String, String> kafkaTemplate;
    private final ObjectMapper objectMapper;

    public void pushCompleted(UUID userId, OffsetDateTime syncedAt, int count) {
        try {
            String payload = objectMapper.writeValueAsString(Map.of(
                    "userId", userId.toString(),
                    "syncedAt", syncedAt.toString(),
                    "count", count
            ));
            kafkaTemplate.send("sync.push.completed", userId.toString(), payload);
        } catch (Exception e) {
            log.warn("Failed to send sync.push.completed event", e);
        }
    }

    public void pullRequested(UUID userId, OffsetDateTime since) {
        try {
            String payload = objectMapper.writeValueAsString(Map.of(
                    "userId", userId.toString(),
                    "since", since != null ? since.toString() : "epoch"
            ));
            kafkaTemplate.send("sync.pull.requested", userId.toString(), payload);
        } catch (Exception e) {
            log.warn("Failed to send sync.pull.requested event", e);
        }
    }
}
