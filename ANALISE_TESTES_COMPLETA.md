# 🧪 ANÁLISE COMPLETA: Estrutura de Testes Funcionais e Unitários

## 📋 Sumário Executivo

Este documento apresenta uma análise profunda da estrutura de testes do OpenProject, identificando padrões, convenções, ferramentas utilizadas e lacunas, especialmente no módulo AI Core.

---

## 🔍 1. BACKEND (Rails/RSpec)

### 1.1 Stack de Testes

#### Ferramentas Principais:
- **RSpec 3.10** - Framework de testes BDD
- **RSpec Rails 5.0** - Integração RSpec com Rails
- **Factory Bot 6.2** - Criação de fixtures dinâmicas
- **Database Cleaner 2.0** - Limpeza de banco entre testes
- **Shoulda Matchers 5.0** - Matchers para validar ActiveRecord
- **WebMock 3.12** - Mock de requisições HTTP
- **Capybara 3.36** - Testes de integração/feature com navegador
- **Selenium WebDriver 4.0** - Automação de navegador
- **Test Prof 1.0** - Otimização de performance de testes

#### Configuração Base:

**`spec/rails_helper.rb`**:
```ruby
ENV['RAILS_ENV'] = 'test'
require 'factory_bot_rails'
require 'rspec/rails'
require 'shoulda/matchers'
require 'test_prof/recipes/rspec/before_all'
require 'test_prof/recipes/rspec/let_it_be'
```

### 1.2 Estrutura de Diretórios

```
spec/
├── cells/              # Testes de células (view components)
├── contracts/          # Testes de contratos de validação
├── controllers/        # Testes unitários de controllers
├── factories/          # Definições de factories (Factory Bot)
├── features/           # Testes de sistema/integração (Capybara)
├── fixtures/           # Arquivos estáticos para testes
├── helpers/            # Testes de helpers
├── lib/                # Testes de bibliotecas
├── mailers/            # Testes de mailers
├── models/             # Testes de modelos
├── permissions/        # Testes de permissões
├── policies/           # Testes de políticas de autorização
├── requests/           # Testes de API (request specs)
├── routing/            # Testes de rotas
├── services/           # Testes de serviços
├── support/            # Helpers e configurações compartilhadas
├── views/              # Testes de views
└── workers/            # Testes de background jobs
```

### 1.3 Padrões de Teste Backend

#### A. Testes de Modelo (Models)

**Estrutura padrão**:
```ruby
require 'rails_helper'

RSpec.describe ModelName, type: :model do
  describe 'associations' do
    it { should belong_to(:parent) }
    it { should have_many(:children) }
  end

  describe 'validations' do
    it { should validate_presence_of(:name) }
    it { should validate_uniqueness_of(:key) }
  end

  describe 'scopes' do
    let!(:active_item) { create(:model, status: 'active') }
    let!(:inactive_item) { create(:model, status: 'inactive') }

    it 'returns only active items' do
      expect(Model.active).to include(active_item)
      expect(Model.active).not_to include(inactive_item)
    end
  end

  describe 'instance methods' do
    let(:model) { build(:model) }

    it 'does something' do
      expect(model.some_method).to eq(expected_value)
    end
  end
end
```

**Características**:
- Uso de `shoulda-matchers` para associações e validações
- `let` e `let!` para setup de dados
- Factory Bot para criação de instâncias
- Contextos organizados por funcionalidade

#### B. Testes de Serviço (Services)

**Estrutura padrão**:
```ruby
require 'rails_helper'

RSpec.describe SomeService, type: :service do
  let(:user) { create(:user) }
  let(:project) { create(:project) }
  let(:service) { described_class.new(user: user) }

  describe '#call' do
    context 'with valid attributes' do
      let(:attributes) { { name: 'Test' } }

      it 'creates the resource' do
        result = service.call(attributes)
        expect(result).to be_success
        expect(result.result).to be_persisted
      end
    end

    context 'with invalid attributes' do
      let(:attributes) { { name: '' } }

      it 'returns errors' do
        result = service.call(attributes)
        expect(result).to be_failure
        expect(result.errors).to be_present
      end
    end
  end
end
```

**Padrões identificados**:
- Services retornam `ServiceResult` (success/failure pattern)
- Uso de `described_class` para referenciar a classe testada
- Contextos separam casos válidos e inválidos
- Stubs/mocks para dependências externas

#### C. Testes de Controller

**Estrutura padrão**:
```ruby
require 'rails_helper'

RSpec.describe SomeController, type: :controller do
  let(:user) { create(:user) }
  let(:project) { create(:project) }

  before do
    allow(User).to receive(:current).and_return(user)
  end

  describe 'GET #index' do
    it 'returns success' do
      get :index, params: { project_id: project.id }
      expect(response).to have_http_status(:success)
    end
  end

  describe 'POST #create' do
    context 'with valid params' do
      let(:params) { { name: 'Test' } }

      it 'creates a new resource' do
        expect {
          post :create, params: params
        }.to change(Model, :count).by(1)
      end
    end
  end
end
```

**Helpers de autenticação**:
- `spec/support/authentication_helpers.rb` - Helpers para login
- `spec/support/shared/permissions.rb` - Testes de permissões
- `as_logged_in_user` - Helper para executar código como usuário

#### D. Testes de API (Request Specs)

**Estrutura padrão**:
```ruby
require 'rails_helper'

RSpec.describe 'API::V3::Resource', type: :request do
  let(:user) { create(:user) }
  let(:project) { create(:project) }

  before do
    login_as user
  end

  describe 'GET /api/v3/resource' do
    it 'returns JSON' do
      get '/api/v3/resource'
      expect(response).to have_http_status(:success)
      expect(json_response['_type']).to eq('Resource')
    end
  end
end
```

### 1.4 Factories (Factory Bot)

**Localização**: `spec/factories/`

**Estrutura típica**:
```ruby
FactoryBot.define do
  factory :model_name do
    sequence(:name) { |n| "Model #{n}" }
    association :parent
    status { 'active' }

    trait :inactive do
      status { 'inactive' }
    end

    trait :with_children do
      after(:create) do |model|
        create_list(:child, 3, parent: model)
      end
    end
  end
end
```

**Padrões**:
- `sequence` para valores únicos
- `association` para relacionamentos
- `traits` para variações
- `after(:create)` para callbacks

### 1.5 Testes de Sistema (Feature Specs)

**Localização**: `spec/features/`

**Ferramentas**: Capybara + Selenium

**Estrutura**:
```ruby
require 'rails_helper'

RSpec.describe 'Feature name', type: :feature, js: true do
  let(:user) { create(:user) }
  let(:project) { create(:project) }

  before do
    login_as user
  end

  scenario 'user can do something' do
    visit "/projects/#{project.identifier}"
    click_on 'Button'
    expect(page).to have_content('Success')
  end
end
```

---

## 🎨 2. FRONTEND (Angular/Jasmine/Karma)

### 2.1 Stack de Testes

#### Ferramentas Principais:
- **Jasmine 3.6** - Framework de testes BDD
- **Karma 6.3** - Test runner
- **Angular Testing Utilities** - TestBed, ComponentFixture
- **HttpClientTestingModule** - Mock de HTTP requests
- **Chrome Headless** - Execução sem interface gráfica

#### Configuração Base:

**`karma.conf.js`**:
```javascript
frameworks: ['jasmine', '@angular-devkit/build-angular'],
browsers: ['ChromeHeadlessNoSandbox'],
reporters: ['spec'],
```

**`frontend/src/test.ts`**:
- Configura TestBed
- Importa Zone.js para testes assíncronos
- Configura i18n shim

### 2.2 Estrutura de Testes Frontend

**Convenção de nomenclatura**: `*.spec.ts` (ao lado do arquivo fonte)

**Estrutura típica**:
```typescript
import { TestBed } from '@angular/core/testing';
import { HttpClientTestingModule } from '@angular/common/http/testing';

describe('ServiceName', () => {
  let service: ServiceName;
  let httpMock: HttpTestingController;

  beforeEach(() => {
    TestBed.configureTestingModule({
      imports: [HttpClientTestingModule],
      providers: [ServiceName]
    });
    service = TestBed.inject(ServiceName);
    httpMock = TestBed.inject(HttpTestingController);
  });

  afterEach(() => {
    httpMock.verify(); // Verifica que não há requisições pendentes
  });

  it('should be created', () => {
    expect(service).toBeTruthy();
  });

  it('should fetch data', () => {
    const mockData = { id: 1, name: 'Test' };

    service.getData().subscribe(data => {
      expect(data).toEqual(mockData);
    });

    const req = httpMock.expectOne('/api/data');
    expect(req.request.method).toBe('GET');
    req.flush(mockData);
  });
});
```

### 2.3 Padrões de Teste Frontend

#### A. Testes de Serviço

**Características**:
- `HttpClientTestingModule` para mock de HTTP
- `HttpTestingController` para controle de requisições
- `TestBed.configureTestingModule` para setup
- `TestBed.inject` para obter instâncias

**Exemplo completo**:
```typescript
describe('AiService', () => {
  let service: AiService;
  let httpMock: HttpTestingController;
  let notificationService: jasmine.SpyObj<HalResourceNotificationService>;

  beforeEach(() => {
    const notificationSpy = jasmine.createSpyObj('HalResourceNotificationService', ['handleRawError']);

    TestBed.configureTestingModule({
      imports: [HttpClientTestingModule],
      providers: [
        AiService,
        { provide: HalResourceNotificationService, useValue: notificationSpy }
      ]
    });

    service = TestBed.inject(AiService);
    httpMock = TestBed.inject(HttpTestingController);
    notificationService = TestBed.inject(HalResourceNotificationService) as jasmine.SpyObj<HalResourceNotificationService>;
  });

  afterEach(() => {
    httpMock.verify();
  });

  describe('getRiskAnalysis', () => {
    it('should return risk analysis', () => {
      const mockResult: RiskAnalysisResult = {
        risk_score: 75,
        risk_level: 'high',
        summary: 'Test',
        key_risks: [],
        recommendations: []
      };

      service.getRiskAnalysis('1').subscribe(result => {
        expect(result).toEqual(mockResult);
      });

      const req = httpMock.expectOne('/ai_core/suggestions?project_id=1&type=risk&cache=true');
      expect(req.request.method).toBe('GET');
      req.flush(mockResult);
    });

    it('should handle errors', () => {
      service.getRiskAnalysis('1').subscribe(
        () => fail('should have failed'),
        (error) => {
          expect(error).toBeTruthy();
          expect(notificationService.handleRawError).toHaveBeenCalled();
        }
      );

      const req = httpMock.expectOne('/ai_core/suggestions?project_id=1&type=risk&cache=true');
      req.error(new ErrorEvent('Network error'));
    });
  });
});
```

#### B. Testes de Componente

**Estrutura padrão**:
```typescript
describe('ComponentName', () => {
  let component: ComponentName;
  let fixture: ComponentFixture<ComponentName>;
  let service: jasmine.SpyObj<SomeService>;

  beforeEach(async () => {
    const serviceSpy = jasmine.createSpyObj('SomeService', ['method']);

    await TestBed.configureTestingModule({
      declarations: [ComponentName],
      imports: [CommonModule, HttpClientTestingModule],
      providers: [
        { provide: SomeService, useValue: serviceSpy }
      ]
    }).compileComponents();

    fixture = TestBed.createComponent(ComponentName);
    component = fixture.componentInstance;
    service = TestBed.inject(SomeService) as jasmine.SpyObj<SomeService>;
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });

  it('should call service on init', () => {
    component.ngOnInit();
    expect(service.method).toHaveBeenCalled();
  });
});
```

**Padrões**:
- `TestBed.compileComponents()` para componentes com templateUrl
- `ComponentFixture` para acesso ao componente e DOM
- `jasmine.createSpyObj` para mocks de serviços
- `detectChanges()` para trigger change detection

---

## 🚨 3. LACUNAS IDENTIFICADAS - MÓDULO AI CORE

### 3.1 Backend - Testes Faltantes

#### A. Modelos

**Arquivos que precisam de testes**:
- `modules/ai_core/app/models/ai_core/ai_config.rb`
- `modules/ai_core/app/models/ai_core/ai_analysis.rb`

**Testes necessários**:

**`spec/models/ai_core/ai_config_spec.rb`**:
```ruby
require 'rails_helper'

RSpec.describe AiCore::AiConfig, type: :model do
  describe 'validations' do
    it { should validate_presence_of(:key) }
    it { should validate_uniqueness_of(:key) }
    it { should validate_presence_of(:value_type) }
    it { should validate_inclusion_of(:value_type).in_array(%w[string integer boolean json]) }
  end

  describe '.get' do
    context 'when config exists' do
      let!(:config) { create(:ai_core_config, key: 'test_key', value: 'test_value', value_type: 'string') }

      it 'returns the value' do
        expect(described_class.get('test_key')).to eq('test_value')
      end
    end

    context 'when config does not exist' do
      it 'returns default value' do
        expect(described_class.get('non_existent', 'default')).to eq('default')
      end
    end
  end

  describe '.set' do
    it 'creates new config' do
      expect {
        described_class.set('new_key', 'new_value')
      }.to change(described_class, :count).by(1)
    end

    it 'updates existing config' do
      config = create(:ai_core_config, key: 'existing', value: 'old')
      described_class.set('existing', 'new')
      expect(config.reload.value).to eq('new')
    end
  end

  describe 'type casting' do
    it 'casts integer correctly' do
      create(:ai_core_config, key: 'int', value: '42', value_type: 'integer')
      expect(described_class.get('int')).to eq(42)
    end

    it 'casts boolean correctly' do
      create(:ai_core_config, key: 'bool', value: 'true', value_type: 'boolean')
      expect(described_class.get('bool')).to eq(true)
    end
  end
end
```

#### B. Serviços

**Arquivos que precisam de testes**:
- `modules/ai_core/app/services/ai_core/risk_analysis_service.rb`
- `modules/ai_core/app/services/ai_core/progress_analysis_service.rb`
- `modules/ai_core/app/services/ai_core/task_suggestion_service.rb`
- `modules/ai_core/app/services/ai_core/ollama_client_service.rb`

**Testes necessários** (exemplo para RiskAnalysisService):

**`spec/services/ai_core/risk_analysis_service_spec.rb`**:
```ruby
require 'rails_helper'

RSpec.describe AiCore::RiskAnalysisService, type: :service do
  let(:project) { create(:project) }
  let(:service) { described_class.new(project.id) }
  let(:mock_client) { instance_double(AiCore::OllamaClientService) }

  before do
    allow(AiCore::OllamaClientService).to receive(:new).and_return(mock_client)
    allow(AiCore::AiConfig).to receive(:enabled?).and_return(true)
    allow(AiCore::AiConfig).to receive(:cache_enabled?).and_return(false)
  end

  describe '#call' do
    context 'with valid response' do
      let(:mock_response) do
        {
          'response' => {
            risk_score: 75,
            risk_level: 'high',
            summary: 'Test',
            key_risks: ['Risk 1'],
            recommendations: ['Rec 1']
          }.to_json
        }
      end

      before do
        allow(mock_client).to receive(:generate).and_return(mock_response)
      end

      it 'returns parsed analysis' do
        result = service.call
        expect(result[:risk_score]).to eq(75)
        expect(result[:risk_level]).to eq('high')
      end
    end

    context 'with invalid JSON' do
      let(:mock_response) { { 'response' => 'invalid json' } }

      before do
        allow(mock_client).to receive(:generate).and_return(mock_response)
      end

      it 'returns error' do
        result = service.call
        expect(result[:error]).to be_present
      end
    end

    context 'when AI is disabled' do
      before do
        allow(AiCore::AiConfig).to receive(:enabled?).and_return(false)
      end

      it 'raises error' do
        expect { service.call }.to raise_error(AiCore::AiServiceError)
      end
    end
  end

  describe 'caching' do
    before do
      allow(AiCore::AiConfig).to receive(:cache_enabled?).and_return(true)
    end

    it 'uses cache when available' do
      cached = create(:ai_core_analysis, 
        project: project, 
        analysis_type: 'risk',
        result: { risk_score: 50 }
      )

      result = service.call
      expect(result[:risk_score]).to eq(50)
      expect(mock_client).not_to have_received(:generate)
    end
  end
end
```

#### C. Controllers

**Arquivos que precisam de testes**:
- `modules/ai_core/app/controllers/ai_core/suggestions_controller.rb`
- `modules/ai_core/app/controllers/ai_core/config_controller.rb`

**Testes necessários**:

**`spec/controllers/ai_core/suggestions_controller_spec.rb`**:
```ruby
require 'rails_helper'

RSpec.describe AiCore::SuggestionsController, type: :controller do
  let(:user) { create(:user) }
  let(:project) { create(:project) }
  let(:service) { instance_double(AiCore::RiskAnalysisService) }

  before do
    allow(User).to receive(:current).and_return(user)
    login_as user
  end

  describe 'GET #index' do
    context 'with permission' do
      before do
        create(:member, user: user, project: project, roles: [create(:role, permissions: [:view_ai_suggestions])])
        allow(AiCore::RiskAnalysisService).to receive(:new).and_return(service)
        allow(service).to receive(:call).and_return({ risk_score: 50 })
      end

      it 'returns success' do
        get :index, params: { project_id: project.id, type: 'risk' }
        expect(response).to have_http_status(:success)
      end

      it 'returns JSON' do
        get :index, params: { project_id: project.id, type: 'risk' }
        json = JSON.parse(response.body)
        expect(json['risk_score']).to eq(50)
      end
    end

    context 'without permission' do
      it 'denies access' do
        get :index, params: { project_id: project.id }
        expect(response).to have_http_status(:forbidden)
      end
    end
  end
end
```

#### D. Concerns

**Arquivos que precisam de testes**:
- `modules/ai_core/app/concerns/ai_core/cacheable.rb`
- `modules/ai_core/app/concerns/ai_core/error_handling.rb`

### 3.2 Frontend - Testes Faltantes

#### A. Serviços

**Arquivo**: `frontend/src/app/features/ai-core/services/ai.service.ts`

**Teste necessário**: `frontend/src/app/features/ai-core/services/ai.service.spec.ts`

#### B. Componentes

**Arquivos que precisam de testes**:
- `frontend/src/app/features/ai-core/components/risk-analysis/risk-analysis.component.ts`
- `frontend/src/app/features/ai-core/components/progress-analysis/progress-analysis.component.ts`
- `frontend/src/app/features/ai-core/components/task-suggestions/task-suggestions.component.ts`
- `frontend/src/app/features/ai-core/ai-core-page.component.ts`

---

## 📊 4. ESTATÍSTICAS E COBERTURA

### 4.1 Backend

**Total de arquivos de teste**: ~1000+ specs
**Categorias**:
- Models: ~262 arquivos
- Services: ~107 arquivos
- Controllers: ~50 arquivos
- Features: ~200 arquivos
- Requests/API: ~120 arquivos

### 4.2 Frontend

**Total de arquivos de teste**: ~45 specs
**Categorias**:
- Services: ~10 arquivos
- Components: ~35 arquivos

### 4.3 Módulo AI Core - Cobertura Atual

**Backend**: ❌ **0%** (nenhum teste existente)
**Frontend**: ❌ **0%** (nenhum teste existente)

---

## 🛠️ 5. COMANDOS PARA EXECUTAR TESTES

### 5.1 Backend (Rails)

```bash
# Todos os testes
bundle exec rspec

# Teste específico
bundle exec rspec spec/models/ai_core/ai_config_spec.rb

# Com filtro
bundle exec rspec spec/models/ --tag focus

# Com seed para reproduzir
bundle exec rspec --seed 12345

# Apenas falhas anteriores
bundle exec rspec --only-failures

# Com paralelização
bundle exec parallel_rspec spec/
```

### 5.2 Frontend (Angular)

```bash
cd frontend

# Todos os testes (watch mode)
npm test

# Uma única execução
npm test -- --watch=false

# Teste específico
npm test -- --include='**/ai.service.spec.ts'

# Com coverage
npm test -- --code-coverage

# Com browser visível (debug)
npm test -- --browsers=Chrome
```

---

## ✅ 6. CHECKLIST DE IMPLEMENTAÇÃO - AI CORE

### Backend

- [ ] Factory para `AiCore::AiConfig`
- [ ] Factory para `AiCore::AiAnalysis`
- [ ] Spec para `AiCore::AiConfig` (model)
- [ ] Spec para `AiCore::AiAnalysis` (model)
- [ ] Spec para `AiCore::RiskAnalysisService`
- [ ] Spec para `AiCore::ProgressAnalysisService`
- [ ] Spec para `AiCore::TaskSuggestionService`
- [ ] Spec para `AiCore::OllamaClientService`
- [ ] Spec para `AiCore::SuggestionsController`
- [ ] Spec para `AiCore::ConfigController`
- [ ] Spec para `AiCore::Cacheable` concern
- [ ] Spec para `AiCore::ErrorHandling` concern
- [ ] Request spec para API endpoints

### Frontend

- [ ] Spec para `AiService`
- [ ] Spec para `RiskAnalysisComponent`
- [ ] Spec para `ProgressAnalysisComponent`
- [ ] Spec para `TaskSuggestionsComponent`
- [ ] Spec para `AiCorePageComponent`
- [ ] Mocks/stubs para serviços dependentes

---

## 📚 7. REFERÊNCIAS E PADRÕES

### 7.1 Convenções RSpec

- Use `describe` para agrupar testes por método/classe
- Use `context` para agrupar por cenário/condição
- Use `it` para casos de teste individuais
- Use `let` para lazy loading de dados
- Use `let!` quando precisar de eager loading
- Use `before`/`after` para setup/teardown

### 7.2 Convenções Angular Testing

- Use `describe` para agrupar testes
- Use `beforeEach` para setup antes de cada teste
- Use `afterEach` para cleanup
- Use `it` para casos individuais
- Mock dependências com `jasmine.createSpyObj`
- Use `TestBed` para configuração de módulos

### 7.3 Best Practices

1. **Isolamento**: Cada teste deve ser independente
2. **Nomenclatura**: Descreva claramente o que está sendo testado
3. **AAA Pattern**: Arrange, Act, Assert
4. **Mocking**: Mock dependências externas (HTTP, serviços)
5. **Factories**: Use factories ao invés de fixtures estáticas
6. **Cobertura**: Busque alta cobertura, mas priorize testes significativos

---

## 🎯 8. PRÓXIMOS PASSOS RECOMENDADOS

1. **Criar factories** para modelos AI Core
2. **Implementar testes de modelos** (base, mais simples)
3. **Implementar testes de serviços** (lógica de negócio)
4. **Implementar testes de controllers** (API)
5. **Implementar testes frontend** (serviços e componentes)
6. **Integrar no CI/CD** (Github Actions já configurado)
7. **Configurar coverage reporting**

---

**Data da Análise**: $(date)
**Analisado por**: AGI de Testes Funcionais e Unitários

