package com.wolfstore.catalogue.dto;

import java.util.UUID;

public record ProductCategoryResponse(
        UUID productId,
        String productName,
        CategoryResponse category,
        UUID id,
        String name,
        String description
) {
}
