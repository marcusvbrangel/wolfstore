package com.wolfstore.inventory.controller;

import com.wolfstore.inventory.dto.ProductResponse;
import com.wolfstore.inventory.service.InventoryService;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api/v1/products")
public class InventoryController {

    private final InventoryService productService;

    public InventoryController(List<ProductResponse> products, InventoryService productService) {
        this.productService = productService;
    }

    @RequestMapping
    public ResponseEntity<List<ProductResponse>> getAllProducts() {
        return ResponseEntity.ok().body(productService.getAllProducts());
    }

}
