import { Component, OnInit, signal } from '@angular/core';
import { CommonModule } from '@angular/common';
import { RouterLink } from '@angular/router';
import { CatalogueService } from '../../services/catalogue.service';
import { ProductResponse } from '../../models/product.model';

@Component({
  selector: 'app-products-list',
  standalone: true,
  imports: [CommonModule, RouterLink],
  templateUrl: './products-list.component.html',
  styleUrl: './products-list.component.css'
})
export class ProductsListComponent implements OnInit {
  protected products = signal<ProductResponse[]>([]);
  protected isLoading = signal(true);
  protected error = signal<string | null>(null);

  constructor(private catalogueService: CatalogueService) {}

  ngOnInit(): void {
    this.loadProducts();
  }

  private loadProducts(): void {
    this.catalogueService.getAllProducts().subscribe({
      next: (data) => {
        this.products.set(data);
        this.isLoading.set(false);
      },
      error: (err) => {
        console.error('Erro ao carregar produtos:', err);
        this.error.set('Erro ao carregar produtos. Tente novamente mais tarde.');
        this.isLoading.set(false);
      }
    });
  }
}