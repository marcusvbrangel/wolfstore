package com.wolfstore.catalogue.controller;

import com.wolfstore.catalogue.dto.ProductResponse;
import com.wolfstore.catalogue.service.CatalogueService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api/v1/catalogs")
public class CatalogueController {

    private static final Logger logger = LoggerFactory.getLogger(CatalogueController.class);
    private final CatalogueService catalogService;

    public CatalogueController(CatalogueService catalogService) {
        this.catalogService = catalogService;
    }

    @RequestMapping
    public ResponseEntity<List<ProductResponse>> getAllProducts() {

        logger.info("Requisição recebida para buscar todos os produtos");

        try {

            List<ProductResponse> products = catalogService.getAllProducts();

            logger.info("Total de produtos recuperados: {}", products.size());
            logger.debug("Produtos: {}", products);

            return ResponseEntity.ok().body(products);

        } catch (Exception e) {
            logger.error("Erro ao buscar produtos", e);
            throw e;
        }
    }

}
