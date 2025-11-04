package com.wolfstore.inventory.controller;

import com.wolfstore.inventory.dto.CategoryResponse;
import com.wolfstore.inventory.dto.ProductResponse;
import com.wolfstore.inventory.model.Product;
import com.wolfstore.inventory.service.ProductService;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api/v1/products")
public class ProductController {

    private final ProductService productService;

    public ProductController(ProductService productService) {
        this.productService = productService;
    }

    @GetMapping
    public ResponseEntity<List<ProductResponse>> findAll() {

        List<ProductResponse> response = productService.findAll().stream()
                .map(this::toProductResponse)
                .toList();

        return ResponseEntity.ok().body(response);

    }

    private ProductResponse toProductResponse(Product product) {

        CategoryResponse categoryResponse = new CategoryResponse(
                product.getCategory().getId(),
                product.getCategory().getName(),
                product.getCategory().getDescription()
        );

        return new ProductResponse(
                product.getId(),
                product.getName(),
                categoryResponse
        );
    }

}
