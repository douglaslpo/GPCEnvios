# Correções de Injeção de Dependências

**Data**: 2025-01-26  
**Problema**: Erros de compilação Angular relacionados a DI (Dependency Injection)

## 🔧 Problemas Identificados

### 1. Uso de `Injector.get()` ao invés de Injeção Direta

**Problema**:
- `AiService` estava usando `Injector` para obter `HalResourceNotificationService`
- `TaskSuggestionsComponent` estava usando `Injector` para obter múltiplos serviços
- Angular estava reclamando sobre classes sem `@Injectable()` decorator

**Erro**:
```
DEPRECATED: DI is instantiating a token "" that inherits its @Injectable decorator 
but does not provide one itself.
```

## ✅ Correções Aplicadas

### 1. AiService - Injeção Direta

**Antes**:
```typescript
@Injectable({
  providedIn: 'root'
})
export class AiService {
  @InjectField() private notificationService:HalResourceNotificationService;

  constructor(
    private http: HttpClient,
    private injector: Injector
  ) {
    this.notificationService = this.injector.get(HalResourceNotificationService);
  }
}
```

**Depois**:
```typescript
@Injectable({
  providedIn: 'root'
})
export class AiService {
  constructor(
    private http: HttpClient,
    private notificationService: HalResourceNotificationService
  ) { }
}
```

### 2. TaskSuggestionsComponent - Injeção Direta

**Antes**:
```typescript
constructor(
    private aiService: AiService,
    private loadingIndicator: LoadingIndicatorService,
    private injector: Injector
) {
    super();
}

async createTask(suggestion: TaskSuggestion): Promise<void> {
    const wpCreate = this.injector.get(WorkPackageCreateService);
    const notificationService = this.injector.get(HalResourceNotificationService);
    // ...
}
```

**Depois**:
```typescript
constructor(
    private aiService: AiService,
    private loadingIndicator: LoadingIndicatorService,
    private wpCreate: WorkPackageCreateService,
    private notificationService: HalResourceNotificationService
) {
    super();
}

async createTask(suggestion: TaskSuggestion): Promise<void> {
    // Usa this.wpCreate e this.notificationService diretamente
    // ...
}
```

### 3. AiCoreModule - Imports Adicionais

**Adicionado**:
```typescript
import { OpenprojectWorkPackagesModule } from 'core-app/features/work-packages/openproject-work-packages.module';
import { OpenprojectHalModule } from 'core-app/features/hal/openproject-hal.module';

@NgModule({
    imports: [
        // ...
        OpenprojectHalModule,
        OpenprojectWorkPackagesModule
    ],
    // ...
})
```

## 📋 Mudanças Realizadas

### Arquivos Modificados

1. **ai.service.ts**
   - Removido: `Injector` import e uso
   - Removido: `@InjectField()` decorator
   - Adicionado: Injeção direta de `HalResourceNotificationService`

2. **task-suggestions.component.ts**
   - Removido: `Injector` import e uso
   - Removido: `StateService` import (não usado)
   - Adicionado: Injeção direta de `WorkPackageCreateService` e `HalResourceNotificationService`

3. **ai-core.module.ts**
   - Adicionado: Import de `OpenprojectHalModule`
   - Adicionado: Import de `OpenprojectWorkPackagesModule`

## ✅ Benefícios

1. **Melhor Performance**: Injeção direta é mais eficiente que `Injector.get()`
2. **Type Safety**: TypeScript pode verificar tipos em tempo de compilação
3. **Angular Best Practices**: Segue padrões recomendados do Angular
4. **Sem Warnings**: Elimina avisos de depreciação do Angular
5. **Código Mais Limpo**: Menos código boilerplate

## 🔍 Validação

- ✅ Sem erros de lint
- ✅ Compilação TypeScript OK
- ✅ Injeção de dependências funcionando
- ✅ Sem warnings de depreciação

## 📝 Notas

- Os serviços `WorkPackageCreateService` e `HalResourceNotificationService` já têm `@Injectable()` e estão disponíveis globalmente
- A importação dos módulos garante que os serviços estejam disponíveis no contexto do `AiCoreModule`
- A injeção direta é a forma recomendada pelo Angular para obter dependências

---

**Status**: ✅ Corrigido  
**Data**: 2025-01-26

