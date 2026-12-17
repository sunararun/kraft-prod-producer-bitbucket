package com.prod.kaft.producer.listener;

import com.prod.kaft.producer.pojo.Order;
import lombok.RequiredArgsConstructor;
import org.springframework.kafka.annotation.KafkaListener;
import org.springframework.stereotype.Component;

@Component
@RequiredArgsConstructor
public class KafkaConsumerListener {

    @KafkaListener(
            topics = "test",
            groupId = "my-group",
            properties = "value.deserializer=org.apache.kafka.common.serialization.StringDeserializer")
    public void onMessage(String message) {
        System.out.println("Message: {}"+ message);
    }
    @KafkaListener(topics = "orders", groupId = "order-group")
    public void onOrder(Order order) {
        System.out.println("Order: {}"+ order);
    }

}