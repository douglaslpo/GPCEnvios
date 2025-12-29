# Modelo de Frontend - Módulo AI Core

## 🎯 Objetivo

Documentar o modelo e melhorias propostas para o frontend Angular que consome o módulo AI Core, seguindo os padrões e componentes do OpenProject.

## 📐 Arquitetura Atual vs. Proposta

### Estado Atual

**Componentes Básicos**:
- ✅ 3 componentes funcionais (Risk, Progress, TaskSuggestions)
- ✅ Serviço HTTP básico
- ✅ Página com sistema de abas
- ⚠️ UI simples sem componentes compartilhados
- ⚠️ Tratamento de erros limitado
- ⚠️ Sem integração com work packages

### Modelo Proposto

**Melhorias Principais**:
1. Integração com componentes OpenProject
2. Estados de loading avançados
3. Tratamento de erros robusto
4. Criação de work packages a partir de sugestões
5. Visualizações e feedback visual
6. Histórico de análises

## 🏗️ Estrutura de Componentes

### Hierarquia Proposta

```
ai-core/
├── services/
│   ├── ai.service.ts                    # Serviço HTTP (melhorado)
│   ├── ai-cache.service.ts              # Gerenciamento de cache local
│   └── ai-state.service.ts              # Estado global do módulo
├── components/
│   ├── shared/
│   │   ├── ai-card/
│   │   │   ├── ai-card.component.ts
│   │   │   ├── ai-card.component.html
│   │   │   └── ai-card.component.sass
│   │   ├── ai-status-indicator/
│   │   │   └── ...
│   │   └── ai-loading-skeleton/
│   │       └── ...
│   ├── risk-analysis/
│   │   ├── risk-analysis.component.ts   # Melhorado
│   │   ├── risk-analysis.component.html # Melhorado
│   │   ├── risk-analysis.component.sass
│   │   └── risk-card/
│   │       └── ...
│   ├── progress-analysis/
│   │   ├── progress-analysis.component.ts
│   │   ├── progress-analysis.component.html
│   │   └── progress-chart/
│   │       └── ...
│   └── task-suggestions/
│       ├── task-suggestions.component.ts
│       ├── task-suggestions.component.html
│       └── suggestion-card/
│           └── ...
├── ai-core-page.component.ts            # Container principal
├── ai-core.module.ts
└── ai-core.routes.ts
```

## 🎨 Componentes Compartilhados

### 1. AiCardComponent

**Propósito**: Card reutilizável para exibir resultados de análises

**Interface**:
```typescript
interface AiCardConfig {
  title: string;
  icon: string;
  status: 'success' | 'warning' | 'error' | 'info';
  content: any;
  actions?: AiCardAction[];
}

interface AiCardAction {
  label: string;
  icon: string;
  action: () => void;
  primary?: boolean;
}
```

**Uso**:
```html
<op-ai-card
  [title]="'Análise de Riscos'"
  [icon]="'icon-warning'"
  [status]="riskLevel"
  [content]="riskData">
</op-ai-card>
```

### 2. AiStatusIndicatorComponent

**Propósito**: Indicador visual do status do Ollama

**Features**:
- Status online/offline
- Última verificação
- Tooltip com detalhes
- Auto-refresh

**Uso**:
```html
<op-ai-status-indicator
  [config]="aiConfig"
  [autoRefresh]="true">
</op-ai-status-indicator>
```

### 3. AiLoadingSkeletonComponent

**Propósito**: Skeleton screen durante carregamento

**Features**:
- Animação suave
- Múltiplos layouts
- Acessibilidade

**Uso**:
```html
<op-ai-loading-skeleton
  [type]="'risk-analysis'"
  *ngIf="loading">
</op-ai-loading-skeleton>
```

## 🔧 Melhorias no AiService

### Versão Atual vs. Melhorada

**Atual**:
```typescript
getRiskAnalysis(projectId: string, useCache: boolean = true): Observable<RiskAnalysisResult> {
  return this.http.get<RiskAnalysisResult>(
    `${this.apiUrl}?project_id=${projectId}&type=risk&cache=${useCache}`
  );
}
```

**Melhorada**:
```typescript
getRiskAnalysis(
  projectId: string, 
  options: {
    useCache?: boolean;
    retry?: boolean;
    timeout?: number;
  } = {}
): Observable<RiskAnalysisResult> {
  const params = new HttpParams()
    .set('project_id', projectId)
    .set('type', 'risk')
    .set('cache', String(options.useCache ?? true));

  return this.http.get<RiskAnalysisResult>(this.apiUrl, { params })
    .pipe(
      retry(options.retry ? 2 : 0),
      timeout(options.timeout ?? 30000),
      catchError(this.handleError('getRiskAnalysis'))
    );
}

private handleError<T>(operation: string) {
  return (error: HttpErrorResponse): Observable<T> => {
    this.notificationService.addError(
      `Erro ao ${operation}: ${error.error?.message || error.message}`
    );
    return throwError(() => error);
  };
}
```

### Novo: AiCacheService

**Propósito**: Gerenciar cache local no frontend

```typescript
@Injectable({ providedIn: 'root' })
export class AiCacheService {
  private cache = new Map<string, { data: any; expires: number }>();

  get<T>(key: string): T | null {
    const cached = this.cache.get(key);
    if (!cached || cached.expires < Date.now()) {
      this.cache.delete(key);
      return null;
    }
    return cached.data as T;
  }

  set(key: string, data: any, ttl: number = 3600000): void {
    this.cache.set(key, {
      data,
      expires: Date.now() + ttl
    });
  }

  clear(): void {
    this.cache.clear();
  }
}
```

## 🎯 Componentes Específicos Melhorados

### RiskAnalysisComponent

**Melhorias**:
- Integração com `LoadingIndicatorService`
- Uso de `HalResourceNotificationService` para erros
- Cards visuais para cada risco
- Gráfico de risco score
- Ações: exportar, compartilhar

**Template Proposto**:
```html
<div class="risk-analysis">
  <!-- Header -->
  <div class="risk-analysis__header">
    <h3>
      <op-icon icon="icon-warning"></op-icon>
      Análise de Riscos
    </h3>
    <button (click)="refresh()" [disabled]="loading">
      <op-icon icon="icon-reload"></op-icon>
      Atualizar
    </button>
  </div>

  <!-- Loading -->
  <op-ai-loading-skeleton
    *ngIf="loading"
    type="risk-analysis">
  </op-ai-loading-skeleton>

  <!-- Error -->
  <op-inline-create
    *ngIf="error && !loading"
    [text]="error"
    [type]="'error'">
    <button (click)="retry()">Tentar novamente</button>
  </op-inline-create>

  <!-- Results -->
  <div *ngIf="result && !loading" class="risk-analysis__content">
    <!-- Risk Score -->
    <div class="risk-score">
      <op-progress-bar
        [value]="result.risk_score * 100"
        [status]="getRiskStatus(result.risk_level)">
      </op-progress-bar>
      <span class="risk-score__label">
        {{ result.risk_level | uppercase }}
      </span>
    </div>

    <!-- Summary -->
    <div class="risk-summary">
      <p>{{ result.summary }}</p>
    </div>

    <!-- Key Risks -->
    <div class="risk-list">
      <h4>Principais Riscos</h4>
      <op-ai-card
        *ngFor="let risk of result.key_risks"
        [title]="risk"
        [status]="'warning'">
      </op-ai-card>
    </div>

    <!-- Recommendations -->
    <div class="risk-recommendations">
      <h4>Recomendações</h4>
      <ul>
        <li *ngFor="let rec of result.recommendations">
          {{ rec }}
        </li>
      </ul>
    </div>
  </div>
</div>
```

### TaskSuggestionsComponent

**Melhorias**:
- Integração com `WorkPackageService` para criar tarefas
- Cards clicáveis para cada sugestão
- Preview antes de criar
- Filtros e busca
- Ações em lote

**Funcionalidade de Criação**:
```typescript
async createWorkPackage(suggestion: TaskSuggestion): Promise<void> {
  const workPackage = {
    subject: suggestion.subject,
    description: suggestion.description,
    estimatedHours: suggestion.estimated_hours,
    priority: this.mapPriority(suggestion.priority),
    project: { href: `/api/v3/projects/${this.projectId}` }
  };

  try {
    const created = await this.workPackageService
      .create(workPackage)
      .toPromise();
    
    this.notificationService.addSuccess(
      `Tarefa "${suggestion.subject}" criada com sucesso!`
    );
    
    // Remove sugestão da lista
    this.result.suggestions = this.result.suggestions.filter(
      s => s !== suggestion
    );
  } catch (error) {
    this.notificationService.addError(
      `Erro ao criar tarefa: ${error.message}`
    );
  }
}
```

## 🎨 Estilos e Design System

### Variáveis SASS

```sass
// ai-core/_variables.sass
$ai-primary-color: #3498db
$ai-success-color: #27ae60
$ai-warning-color: #f39c12
$ai-error-color: #e74c3c

$ai-card-padding: 20px
$ai-card-border-radius: 8px
$ai-card-shadow: 0 2px 4px rgba(0, 0, 0, 0.1)

$ai-transition-duration: 0.3s
```

### Mixins Reutilizáveis

```sass
// ai-core/_mixins.sass
=ai-card-base
  background: white
  border-radius: $ai-card-border-radius
  padding: $ai-card-padding
  box-shadow: $ai-card-shadow
  transition: all $ai-transition-duration

=ai-status-badge($color)
  display: inline-block
  padding: 4px 8px
  border-radius: 4px
  background: $color
  color: white
  font-size: 0.85em
  font-weight: bold
```

## 🔄 Estados e Gerenciamento

### AiStateService

**Propósito**: Gerenciar estado global do módulo

```typescript
@Injectable({ providedIn: 'root' })
export class AiStateService {
  private configSubject = new BehaviorSubject<AiConfig | null>(null);
  public config$ = this.configSubject.asObservable();

  private analysesSubject = new BehaviorSubject<Map<string, any>>(new Map());
  public analyses$ = this.analysesSubject.asObservable();

  updateConfig(config: AiConfig): void {
    this.configSubject.next(config);
  }

  cacheAnalysis(type: string, projectId: string, data: any): void {
    const key = `${projectId}_${type}`;
    const current = this.analysesSubject.value;
    current.set(key, data);
    this.analysesSubject.next(new Map(current));
  }

  getCachedAnalysis(type: string, projectId: string): any {
    const key = `${projectId}_${type}`;
    return this.analysesSubject.value.get(key);
  }
}
```

## 📱 Responsividade

### Breakpoints

```sass
// Mobile first
.ai-core-page
  padding: 15px

  @media (min-width: 768px)
    padding: 20px
    max-width: 1200px
    margin: 0 auto

  @media (min-width: 1024px)
    display: grid
    grid-template-columns: 250px 1fr
    gap: 20px
```

## ♿ Acessibilidade

### Melhorias

1. **ARIA Labels**: Todos os botões e ações
2. **Keyboard Navigation**: Suporte completo
3. **Screen Readers**: Textos descritivos
4. **Focus Management**: Indicadores visuais
5. **Color Contrast**: WCAG AA compliant

**Exemplo**:
```html
<button
  (click)="refresh()"
  [attr.aria-label]="'Atualizar análise de riscos'"
  [attr.aria-busy]="loading">
  <op-icon icon="icon-reload"></op-icon>
  <span class="sr-only">Atualizar</span>
</button>
```

## 🧪 Testes

### Estrutura de Testes

```
ai-core/
├── services/
│   ├── ai.service.spec.ts
│   └── ai-cache.service.spec.ts
├── components/
│   ├── risk-analysis/
│   │   └── risk-analysis.component.spec.ts
│   └── ...
└── ai-core-page.component.spec.ts
```

### Exemplo de Teste

```typescript
describe('RiskAnalysisComponent', () => {
  let component: RiskAnalysisComponent;
  let service: AiService;
  let notificationService: HalResourceNotificationService;

  beforeEach(() => {
    // Setup
  });

  it('should load risk analysis on init', fakeAsync(() => {
    const mockResult: RiskAnalysisResult = {
      risk_score: 0.75,
      risk_level: 'high',
      summary: 'Test',
      key_risks: [],
      recommendations: []
    };

    spyOn(service, 'getRiskAnalysis').and.returnValue(of(mockResult));
    
    component.ngOnInit();
    tick();
    
    expect(component.result).toEqual(mockResult);
    expect(component.loading).toBeFalse();
  }));

  it('should handle errors gracefully', () => {
    const error = new HttpErrorResponse({ status: 500 });
    spyOn(service, 'getRiskAnalysis').and.returnValue(throwError(() => error));
    spyOn(notificationService, 'addError');

    component.loadAnalysis();

    expect(notificationService.addError).toHaveBeenCalled();
    expect(component.error).toBeTruthy();
  });
});
```

## 🚀 Performance

### Otimizações

1. **OnPush Change Detection**: Todos os componentes
2. **Lazy Loading**: Componentes carregados sob demanda
3. **Debounce**: Para refresh automático
4. **Virtual Scrolling**: Para listas longas
5. **Image Lazy Loading**: Para gráficos

**Exemplo**:
```typescript
@Component({
  selector: 'op-task-suggestions',
  changeDetection: ChangeDetectionStrategy.OnPush,
  // ...
})
```

## 📊 Integração com Work Packages

### Menu Contextual

Adicionar opção no menu de work packages:

```typescript
// work-package-context-menu.ts
{
  key: 'ai-suggestions',
  icon: 'icon-lightbulb',
  label: 'Sugestões de IA',
  action: () => this.openAiSuggestions(workPackage)
}
```

### Widget no Dashboard

```typescript
// dashboard-widget.ts
{
  name: 'ai-insights',
  component: AiInsightsWidgetComponent,
  position: 'right'
}
```

## 📝 Checklist de Implementação

### Fase 1: Fundação
- [ ] Criar componentes compartilhados (AiCard, AiStatusIndicator)
- [ ] Melhorar AiService com retry e timeout
- [ ] Integrar LoadingIndicatorService
- [ ] Integrar HalResourceNotificationService

### Fase 2: Componentes
- [ ] Melhorar RiskAnalysisComponent
- [ ] Melhorar ProgressAnalysisComponent
- [ ] Melhorar TaskSuggestionsComponent
- [ ] Adicionar skeleton screens

### Fase 3: Funcionalidades
- [ ] Implementar criação de work packages
- [ ] Adicionar filtros e busca
- [ ] Adicionar histórico de análises
- [ ] Adicionar export de relatórios

### Fase 4: UX
- [ ] Adicionar animações
- [ ] Melhorar feedback visual
- [ ] Adicionar tooltips
- [ ] Implementar modais

### Fase 5: Integração
- [ ] Menu contextual em work packages
- [ ] Widget no dashboard
- [ ] Notificações automáticas

---

**Última Atualização**: 2025-01-26
**Versão**: 1.0.0


