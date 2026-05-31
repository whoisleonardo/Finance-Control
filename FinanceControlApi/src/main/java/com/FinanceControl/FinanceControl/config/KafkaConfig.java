package com.FinanceControl.FinanceControl.config;

import org.apache.kafka.clients.admin.NewTopic;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.kafka.config.TopicBuilder;

@Configuration
public class KafkaConfig {
    @Bean
    public NewTopic syncPushCompletedTopic() {
        return TopicBuilder.name("sync.push.completed").partitions(3).replicas(1).build();
    }
    @Bean
    public NewTopic syncPullRequestedTopic() {
        return TopicBuilder.name("sync.pull.requested").partitions(3).replicas(1).build();
    }
}
