package com.wolfstore.inventory.service;

import com.wolfstore.inventory.dto.CategoryResponse;
import com.wolfstore.inventory.dto.ProductResponse;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

@Service
public class InventoryService {

    public List<ProductResponse> getAllProducts() {

        List<ProductResponse> productList = new ArrayList<>();

        String[] categories = {"Eletrônicos", "Roupas", "Livros", "Alimentos", "Esportes"};
        String[] productNames = {
                "Notebook", "Mouse", "Teclado", "Monitor", "Fone de Ouvido",
                "Camiseta", "Calça", "Jaqueta", "Sapato", "Boné",
                "Harry Potter", "Clean Code", "Design Patterns", "Java Concurrency", "Spring in Action",
                "Arroz", "Feijão", "Macarrão", "Óleo", "Sal",
                "Bola de Futebol", "Raquete de Tênis", "Bicicleta", "Patins", "Bola de Basquete"
        };

        for (int i = 0; i < 20; i++) {
            UUID productId = UUID.randomUUID();
            String productName = productNames[i % productNames.length];

            CategoryResponse category = new CategoryResponse(
                    UUID.randomUUID(),
                    categories[i % categories.length],
                    "Categoria de " + categories[i % categories.length]
            );

            ProductResponse product = new ProductResponse(
                    productId,
                    productName + " #" + (i + 1),
                    category
            );

            productList.add(product);
        }

        return productList;
    }


}
