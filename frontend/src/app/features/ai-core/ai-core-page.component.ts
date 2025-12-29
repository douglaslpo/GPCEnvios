import { Component, OnInit, ChangeDetectionStrategy } from '@angular/core';
import { CurrentProjectService } from 'core-app/core/current-project/current-project.service';
import { AiService, AiConfig } from './services/ai.service';
import { UntilDestroyedMixin } from 'core-app/shared/helpers/angular/until-destroyed.mixin';
import { HalResourceNotificationService } from 'core-app/features/hal/services/hal-resource-notification.service';
import { finalize } from 'rxjs/operators';

@Component({
    template: `
    <div class="ai-core-page">
      <div class="ai-header">
        <div class="ai-header-content">
        <h2>
          <i class="icon-lightbulb"></i>
          Assistente de IA - Gwen
        </h2>
          <p class="ai-subtitle">Powered by Ollama</p>
        </div>
        <div class="ai-status-container" *ngIf="config">
          <div class="ai-status" [ngClass]="'status-' + (config.health_check ? 'online' : 'offline')">
            <span class="status-indicator"></span>
            <span class="status-text">
              {{ config.health_check ? 'Online' : 'Offline' }}
          </span>
          </div>
          <div class="ai-config-info" *ngIf="config.enabled">
            <span class="config-label">Modelo:</span>
            <span class="config-value">{{ config.ollama_model }}</span>
          </div>
        </div>
      </div>
      
      <div class="ai-tabs">
        <button 
          *ngFor="let tab of tabs" 
          [class.active]="activeTab === tab.id"
          (click)="activeTab = tab.id"
          class="tab-button"
          [attr.aria-label]="'Aba ' + tab.label">
          <i [class]="'icon-' + tab.icon"></i>
          {{ tab.label }}
        </button>
      </div>

      <div class="ai-content">
        <div *ngIf="activeTab === 'risk'">
          <op-risk-analysis [projectId]="projectId"></op-risk-analysis>
        </div>
        <div *ngIf="activeTab === 'progress'">
          <op-progress-analysis [projectId]="projectId"></op-progress-analysis>
        </div>
        <div *ngIf="activeTab === 'tasks'">
          <op-task-suggestions [projectId]="projectId"></op-task-suggestions>
        </div>
      </div>
    </div>
  `,
    styles: [`
    .ai-core-page { 
      padding: 2rem; 
      max-width: 1400px; 
      margin: 0 auto; 
      background: #f8f9fa;
      min-height: calc(100vh - 100px);
    }
    
    .ai-header { 
      margin-bottom: 2rem; 
      padding: 1.5rem;
      background: white;
      border-radius: 8px;
      box-shadow: 0 2px 4px rgba(0,0,0,0.1);
      display: flex;
      justify-content: space-between;
      align-items: flex-start;
      gap: 2rem;
    }
    
    .ai-header-content {
      flex: 1;
    }
    
    .ai-header h2 { 
      margin: 0 0 0.5rem 0; 
      color: #2c3e50; 
      display: flex;
      align-items: center;
      gap: 0.75rem;
      font-size: 1.75rem;
      font-weight: 600;
    }
    
    .ai-header h2 i {
      color: #f39c12;
      font-size: 1.5rem;
    }
    
    .ai-subtitle { 
      margin: 0; 
      color: #7f8c8d; 
      font-size: 0.9rem; 
      font-style: italic;
    }
    
    .ai-status-container {
      display: flex;
      flex-direction: column;
      align-items: flex-end;
      gap: 0.5rem;
    }
    
    .ai-status {
      display: flex;
      align-items: center;
      gap: 0.5rem;
      padding: 0.5rem 1rem;
      border-radius: 20px;
      font-size: 0.9rem;
      font-weight: 500;
    }
    
    .status-indicator {
      width: 10px;
      height: 10px;
      border-radius: 50%;
      display: inline-block;
    }
    
    .status-online {
      background: #d4edda;
      color: #155724;
    }
    
    .status-online .status-indicator {
      background: #27ae60;
      box-shadow: 0 0 8px rgba(39, 174, 96, 0.5);
    }
    
    .status-offline {
      background: #f8d7da;
      color: #721c24;
    }
    
    .status-offline .status-indicator {
      background: #e74c3c;
    }
    
    .ai-config-info {
      font-size: 0.85rem;
      color: #666; 
      display: flex;
      gap: 0.5rem;
    }
    
    .config-label {
      font-weight: 500;
    }
    
    .config-value {
      color: #3498db;
    }
    
    .ai-tabs {
      display: flex;
      gap: 0.5rem;
      margin-bottom: 2rem;
      background: white;
      padding: 0.5rem;
      border-radius: 8px;
      box-shadow: 0 2px 4px rgba(0,0,0,0.1);
    }
    
    .tab-button {
      padding: 0.75rem 1.5rem;
      border: none;
      background: transparent;
      cursor: pointer;
      border-radius: 4px;
      transition: all 0.3s;
      display: flex;
      align-items: center;
      gap: 0.5rem;
      color: #666;
      font-weight: 500;
    }
    
    .tab-button:hover:not(.active) {
      background: #f5f5f5;
      color: #3498db;
    }
    
    .tab-button.active {
      background: #3498db;
      color: white;
      box-shadow: 0 2px 4px rgba(52, 152, 219, 0.3);
    }
    
    .tab-button i {
      font-size: 1.1rem;
    }
    
    .ai-content {
      margin-top: 0;
    }
    
    @media (max-width: 768px) {
      .ai-core-page {
        padding: 1rem;
      }
      
      .ai-header {
        flex-direction: column;
        gap: 1rem;
      }
      
      .ai-status-container {
        align-items: flex-start;
        width: 100%;
      }
      
      .ai-tabs {
        overflow-x: auto;
        -webkit-overflow-scrolling: touch;
      }
    }
  `],
    changeDetection: ChangeDetectionStrategy.OnPush
})
export class AiCorePageComponent extends UntilDestroyedMixin implements OnInit {
    public projectId: string;
    public activeTab = 'risk';
    public config: AiConfig | null = null;
    public loadingConfig = false;

    tabs = [
      { id: 'risk', label: 'Análise de Riscos', icon: 'warning' },
      { id: 'progress', label: 'Análise de Progresso', icon: 'progress' },
      { id: 'tasks', label: 'Sugestões de Tarefas', icon: 'add' }
    ];

    constructor(
      private currentProject: CurrentProjectService,
      private aiService: AiService,
      private notificationService: HalResourceNotificationService
    ) {
        super();
        if (this.currentProject.id) {
            this.projectId = this.currentProject.id;
        }
    }

    ngOnInit(): void {
      this.loadConfig();
    }

    loadConfig(): void {
      this.loadingConfig = true;
      this.aiService.getConfig()
        .pipe(
          this.untilDestroyed(),
          finalize(() => this.loadingConfig = false)
        )
        .subscribe(
          (config) => {
            this.config = config;
            // Notificações de status são mostradas visualmente no header
            // Não precisamos de notificações popup aqui
          },
          (err) => {
            this.notificationService.handleRawError(err);
          }
      );
    }
}
