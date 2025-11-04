package com.wolfstore.catalogue.service;

import com.wolfstore.catalogue.client.ProductClient;
import com.wolfstore.catalogue.controller.CatalogueController;
import com.wolfstore.catalogue.dto.ProductResponse;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public class CatalogueService {

    private static final Logger logger = LoggerFactory.getLogger(CatalogueController.class);

    private final ProductClient productClient;

    public CatalogueService(ProductClient productClient) {
        this.productClient = productClient;
    }

    public List<ProductResponse> getAllProducts() {

        logger.info("catalogue - service");

        try {
            return productClient.getAllProducts();
        } catch (Exception e) {
            throw new RuntimeException("Erro ao buscar produtos do inventory", e);
        }

    }
}
