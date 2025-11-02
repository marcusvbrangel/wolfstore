package com.wolfstore.catalogue.controller;

import com.wolfstore.catalogue.dto.ProductResponse;
import com.wolfstore.catalogue.service.CatalogueService;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api/v1/catalogs")
public class CatalogueController {

    private final CatalogueService catalogService;

    public CatalogueController(CatalogueService catalogService) {
        this.catalogService = catalogService;
    }

    @RequestMapping
    public ResponseEntity<List<ProductResponse>> getAllProducts() {
        return ResponseEntity.ok().body(catalogService.getAllProducts());
    }

}
