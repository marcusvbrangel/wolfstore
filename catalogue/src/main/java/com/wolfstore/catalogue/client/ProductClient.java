package com.wolfstore.catalogue.client;

import com.wolfstore.catalogue.dto.ProductResponse;
import org.springframework.stereotype.Component;
import org.springframework.web.reactive.function.client.WebClient;

import java.util.List;

@Component
public class ProductClient {

    private final WebClient inventoryWebClient;

    public ProductClient(WebClient inventoryWebClient) {
        this.inventoryWebClient = inventoryWebClient;
    }

    public List<ProductResponse> getAllProducts() {
        return inventoryWebClient
            .get()
            .uri("/api/v1/products")
            .retrieve()
            .bodyToFlux(ProductResponse.class)
            .collectList()
            .block();
    }
}
