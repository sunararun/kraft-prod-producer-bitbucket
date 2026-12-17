package com.prod.kaft.producer.config;

import org.apache.kafka.clients.admin.NewTopic;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.kafka.config.TopicBuilder;
import org.springframework.kafka.support.converter.RecordMessageConverter;
import org.springframework.kafka.support.converter.StringJacksonJsonMessageConverter;

@Configuration
public class KafkaTopicConfig {

    @Bean
    public NewTopic testTopic() {
        return TopicBuilder.name("test")
                .partitions(3)
                .replicas(3)
                .build();
    }

    @Bean
    public RecordMessageConverter messageConverter() {
        return new StringJacksonJsonMessageConverter(); // Spring Kafka 4: StringJacksonJsonMessageConverter
    }
}