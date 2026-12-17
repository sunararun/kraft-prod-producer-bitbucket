package com.prod.kaft.producer.controller;

import com.prod.kaft.producer.config.ProducerConfiguration;
import com.prod.kaft.producer.pojo.Order;
import lombok.AllArgsConstructor;
import lombok.RequiredArgsConstructor;
import org.springframework.kafka.core.KafkaTemplate;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/kafka/producer")
@RequiredArgsConstructor
public class KafkaController {

    private final KafkaTemplate<String, Order> orderTemplate;
    private final KafkaTemplate<String, String> stringTemplate;

    @GetMapping("/send")
    public String sendMessage(@RequestParam String message) {
        stringTemplate.send("messages", message);
        return "Message submitted";
    }

    @PostMapping("/order")
    public String sendOrder(@RequestBody Order order) {
        orderTemplate.send("orders", order);
        return "Order submitted";
    }
}