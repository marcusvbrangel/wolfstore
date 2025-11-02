package com.wolfstore.inventory.dto;

import java.util.UUID;

public record ProductResponse(
        UUID id,
        String name,
        CategoryResponse category
) {}