import { Component, OnInit, signal } from '@angular/core';
import { CommonModule } from '@angular/common';
import { ReactiveFormsModule, FormBuilder, FormGroup, Validators } from '@angular/forms';
import { ActivatedRoute, Router } from '@angular/router';
import { CatalogueService } from '../../services/catalogue.service';
import { ProductResponse, CategoryResponse } from '../../models/product.model';

@Component({
  selector: 'app-product-detail',
  standalone: true,
  imports: [CommonModule, ReactiveFormsModule],
  templateUrl: './product-detail.component.html',
  styleUrl: './product-detail.component.css'
})
export class ProductDetailComponent implements OnInit {
  protected form!: FormGroup;
  protected isLoading = signal(true);
  protected isSaving = signal(false);
  protected error = signal<string | null>(null);
  protected success = signal<string | null>(null);
  protected isEditMode = signal(false);
  protected productId: string | null = null;

  protected categories: CategoryResponse[] = [
    {
      id: '1',
      name: 'Eletrônicos',
      description: 'Produtos eletrônicos em geral'
    },
    {
      id: '2',
      name: 'Roupas',
      description: 'Vestuário e acessórios'
    },
    {
      id: '3',
      name: 'Livros',
      description: 'Publicações e livros diversos'
    }
  ];

  constructor(
    private fb: FormBuilder,
    private catalogueService: CatalogueService,
    private route: ActivatedRoute,
    private router: Router
  ) {
    this.createForm();
  }

  ngOnInit(): void {
    this.route.paramMap.subscribe((params) => {
      this.productId = params.get('id');
      if (this.productId && this.productId !== 'new') {
        this.isEditMode.set(true);
        this.loadProduct(this.productId);
      } else {
        this.isLoading.set(false);
      }
    });
  }

  private createForm(): void {
    this.form = this.fb.group({
      name: ['', [Validators.required, Validators.minLength(3)]],
      category: ['', Validators.required]
    });
  }

  private loadProduct(id: string): void {
    this.catalogueService.getProductById(id).subscribe({
      next: (product) => {
        this.form.patchValue({
          name: product.name,
          category: product.category.id
        });
        this.isLoading.set(false);
      },
      error: (err) => {
        console.error('Erro ao carregar produto:', err);
        this.error.set('Erro ao carregar o produto. Tente novamente.');
        this.isLoading.set(false);
      }
    });
  }

  protected onSubmit(): void {
    if (this.form.invalid) {
      this.error.set('Por favor, preencha todos os campos corretamente.');
      return;
    }

    this.isSaving.set(true);
    this.error.set(null);
    this.success.set(null);

    const selectedCategory = this.categories.find(
      (cat) => cat.id === this.form.value.category
    )!;

    const productData = {
      name: this.form.value.name,
      category: selectedCategory
    };

    const request = this.isEditMode()
      ? this.catalogueService.updateProduct(this.productId!, productData)
      : this.catalogueService.createProduct(productData);

    request.subscribe({
      next: (response) => {
        this.success.set(
          this.isEditMode()
            ? 'Produto atualizado com sucesso!'
            : 'Produto criado com sucesso!'
        );
        this.isSaving.set(false);
        setTimeout(() => {
          this.router.navigate(['/products']);
        }, 1500);
      },
      error: (err) => {
        console.error('Erro ao salvar produto:', err);
        this.error.set('Erro ao salvar o produto. Tente novamente.');
        this.isSaving.set(false);
      }
    });
  }

  protected onDelete(): void {
    if (!this.productId || !this.isEditMode()) return;

    if (!confirm('Tem certeza que deseja deletar este produto?')) {
      return;
    }

    this.isSaving.set(true);
    this.error.set(null);

    this.catalogueService.deleteProduct(this.productId).subscribe({
      next: () => {
        this.success.set('Produto deletado com sucesso!');
        this.isSaving.set(false);
        setTimeout(() => {
          this.router.navigate(['/products']);
        }, 1500);
      },
      error: (err) => {
        console.error('Erro ao deletar produto:', err);
        this.error.set('Erro ao deletar o produto. Tente novamente.');
        this.isSaving.set(false);
      }
    });
  }

  protected onCancel(): void {
    this.router.navigate(['/products']);
  }

  protected get isFormValid(): boolean {
    return this.form.valid && !this.isSaving();
  }

  protected get buttonText(): string {
    if (this.isSaving()) {
      return 'Salvando...';
    }
    return this.isEditMode() ? 'Atualizar Produto' : 'Criar Produto';
  }

  protected get pageTitle(): string {
    return this.isEditMode() ? 'Editar Produto' : 'Novo Produto';
  }

  protected getCategoryDescription(): string {
    const categoryId = this.form.get('category')?.value;
    if (!categoryId) return '';
    const category = this.categories.find((cat) => cat.id === categoryId);
    return category?.description || '';
  }
}