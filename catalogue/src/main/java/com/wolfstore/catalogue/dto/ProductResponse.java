package com.wolfstore.catalogue.dto;

import java.util.UUID;

public record ProductResponse(
        UUID id,
        String name,
        CategoryResponse category
) {}