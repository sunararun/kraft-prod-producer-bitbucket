package com.prod.kaft.producer.pojo;

public class Order {

    private Long id;
    private String item;
    private Integer quantity;
    private Double price;

    // Required by Jackson for deserialization
    public Order() {
    }

    public Order(Long id, String item, Integer quantity, Double price) {
        this.id = id;
        this.item = item;
        this.quantity = quantity;
        this.price = price;
    }

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public String getItem() { return item; }
    public void setItem(String item) { this.item = item; }

    public Integer getQuantity() { return quantity; }
    public void setQuantity(Integer quantity) { this.quantity = quantity; }

    public Double getPrice() { return price; }
    public void setPrice(Double price) { this.price = price; }

    @Override
    public String toString() {
        return "Order{id=" + id + ", item='" + item + "', quantity=" + quantity
                + ", price=" + price + '}';
    }
}