package com.wolfstore.inventory.controller;

import com.wolfstore.inventory.dto.CategoryResponse;
import com.wolfstore.inventory.model.Category;
import com.wolfstore.inventory.service.CategoryService;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api/v1/categories")
public class CategoryController {

    private final CategoryService categoryService;

    public CategoryController(CategoryService categoryService) {
        this.categoryService = categoryService;
    }

    @GetMapping
    public ResponseEntity<List<CategoryResponse>> findAll() {

        List<CategoryResponse> response = categoryService.findAll().stream()
                .map(this::toCategoryResponse)
                .toList();

        return ResponseEntity.ok().body(response);

    }

    private CategoryResponse toCategoryResponse(Category category) {

        return new CategoryResponse(
                category.getId(),
                category.getName(),
                category.getDescription()
        );

    }

}
