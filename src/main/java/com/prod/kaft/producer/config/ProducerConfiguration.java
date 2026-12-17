package com.prod.kaft.producer.config;

import com.prod.kaft.producer.pojo.Order;
import lombok.AllArgsConstructor;
import org.apache.kafka.clients.producer.ProducerConfig;
import org.apache.kafka.common.serialization.StringSerializer;
import org.springframework.boot.kafka.autoconfigure.KafkaProperties;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.kafka.core.DefaultKafkaProducerFactory;
import org.springframework.kafka.core.KafkaTemplate;
import org.springframework.kafka.core.ProducerFactory;
import org.springframework.kafka.support.serializer.JacksonJsonSerializer;

@Configuration
@AllArgsConstructor
public class ProducerConfiguration {

    @Bean
    ProducerFactory<String, Order> orderProducerFactory(KafkaProperties props) {
        var config = props.buildProducerProperties();
        config.put(ProducerConfig.VALUE_SERIALIZER_CLASS_CONFIG, JacksonJsonSerializer.class);
        return new DefaultKafkaProducerFactory<>(config);
    }

    @Bean
    ProducerFactory<String, String> stringProducerFactory(KafkaProperties props) {
        var config = props.buildProducerProperties();
        config.put(ProducerConfig.VALUE_SERIALIZER_CLASS_CONFIG, StringSerializer.class);
        return new DefaultKafkaProducerFactory<>(config);
    }

    @Bean
    KafkaTemplate<String, Order> orderTemplate(ProducerFactory<String, Order> factory) {
        return new KafkaTemplate<>(factory);
    }

    @Bean
    KafkaTemplate<String, String> stringTemplate(ProducerFactory<String, String> factory) {
        return new KafkaTemplate<>(factory);
    }
}