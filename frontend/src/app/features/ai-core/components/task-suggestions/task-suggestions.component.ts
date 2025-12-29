import { Component, Input, OnInit, ChangeDetectionStrategy, ViewChild, ElementRef, Injector } from '@angular/core';
import { AiService, TaskSuggestionResult, TaskSuggestion } from '../../services/ai.service';
import { LoadingIndicatorService } from 'core-app/core/loading-indicator/loading-indicator.service';
import { UntilDestroyedMixin } from 'core-app/shared/helpers/angular/until-destroyed.mixin';
import { WorkPackageCreateService } from 'core-app/features/work-packages/components/wp-new/wp-create.service';
import { HalResourceNotificationService } from 'core-app/features/hal/services/hal-resource-notification.service';
import { InjectField } from 'core-app/shared/helpers/angular/inject-field.decorator';
import { finalize } from 'rxjs/operators';
import { WorkPackageChangeset } from 'core-app/features/work-packages/components/wp-edit/work-package-changeset';
import { WorkPackageResource } from 'core-app/features/hal/resources/work-package-resource';
import { APIV3Service } from 'core-app/core/apiv3/api-v3.service';
import { HalResourceEditingService } from 'core-app/shared/components/fields/edit/services/hal-resource-editing.service';

@Component({
    selector: 'op-task-suggestions',
    templateUrl: './task-suggestions.component.html',
    styleUrls: ['./task-suggestions.component.sass'],
    changeDetection: ChangeDetectionStrategy.OnPush
})
export class TaskSuggestionsComponent extends UntilDestroyedMixin implements OnInit {
    @Input() projectId: string;
    @Input() workPackageId?: string;
    @ViewChild('loadingIndicator', { static: true }) loadingIndicatorElement: ElementRef;

    @InjectField() apiV3Service:APIV3Service;
    @InjectField() wpCreate:WorkPackageCreateService;
    @InjectField() notificationService:HalResourceNotificationService;
    @InjectField() halEditing:HalResourceEditingService;

    result: TaskSuggestionResult | null = null;
    loading = false;
    error: string | null = null;
    creatingTask = false;

    constructor(
        private aiService: AiService,
        private loadingIndicator: LoadingIndicatorService,
        public readonly injector:Injector
    ) {
        super();
    }

    ngOnInit(): void {
        if (this.projectId) {
            this.loadSuggestions();
        }
    }

    loadSuggestions(useCache: boolean = true): void {
        this.loading = true;
        this.error = null;

        const indicator = this.loadingIndicatorElement
            ? this.loadingIndicator.indicator(this.loadingIndicatorElement.nativeElement)
            : null;

        if (indicator) {
            indicator.start();
        }

        this.aiService.getTaskSuggestions(this.projectId, this.workPackageId, { useCache, retry: true })
            .pipe(
                this.untilDestroyed(),
                finalize(() => {
                    this.loading = false;
                    if (indicator) {
                        indicator.delayedStop();
                    }
                })
            )
            .subscribe(
                (data: TaskSuggestionResult) => {
                    this.result = data;
                    this.error = null;
                },
                (err: Error) => {
                    this.error = err.message || 'Falha ao carregar sugestões de tarefas.';
                    this.result = null;
                }
            );
    }

    retry(): void {
        this.loadSuggestions(false); // Força recarregar sem cache
    }

    async createTask(suggestion: TaskSuggestion): Promise<void> {
        // TODO: Implementar criação de work package
        console.log('Criar tarefa:', suggestion);
        this.notificationService.showGeneralError('Funcionalidade de criação de tarefas será implementada em breve.');
    }

    getPriorityLabel(priority: string): string {
        const labels: { [key: string]: string } = {
            'high': 'Alta',
            'normal': 'Normal',
            'low': 'Baixa'
        };
        return labels[priority] || priority;
    }
}

