package com.wolfstore.catalogue.service;

import com.wolfstore.catalogue.dto.ProductResponse;
import org.springframework.stereotype.Service;
import org.springframework.web.reactive.function.client.WebClient;
import reactor.core.publisher.Flux;

import java.util.List;

@Service
public class ProductService {

    private final WebClient inventoryWebClient;

    public ProductService(WebClient inventoryWebClient) {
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

    public Flux<ProductResponse> getAllProductsReactive() {
        return inventoryWebClient
            .get()
            .uri("/api/v1/products")
            .retrieve()
            .bodyToFlux(ProductResponse.class);
    }
}
