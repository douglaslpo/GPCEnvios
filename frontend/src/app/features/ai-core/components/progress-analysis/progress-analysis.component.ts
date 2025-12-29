import { Component, Input, OnInit, ChangeDetectionStrategy, ViewChild, ElementRef } from '@angular/core';
import { AiService, ProgressAnalysisResult } from '../../services/ai.service';
import { LoadingIndicatorService } from 'core-app/core/loading-indicator/loading-indicator.service';
import { UntilDestroyedMixin } from 'core-app/shared/helpers/angular/until-destroyed.mixin';
import { finalize } from 'rxjs/operators';

@Component({
    selector: 'op-progress-analysis',
    templateUrl: './progress-analysis.component.html',
    styleUrls: ['./progress-analysis.component.sass'],
    changeDetection: ChangeDetectionStrategy.OnPush
})
export class ProgressAnalysisComponent extends UntilDestroyedMixin implements OnInit {
    @Input() projectId: string;
    @ViewChild('loadingIndicator', { static: true }) loadingIndicatorElement: ElementRef;

    result: ProgressAnalysisResult | null = null;
    loading = false;
    error: string | null = null;

    constructor(
        private aiService: AiService,
        private loadingIndicator: LoadingIndicatorService
    ) {
        super();
    }

    ngOnInit(): void {
        if (this.projectId) {
            this.loadAnalysis();
        }
    }

    loadAnalysis(useCache: boolean = true): void {
        this.loading = true;
        this.error = null;

        const indicator = this.loadingIndicatorElement
            ? this.loadingIndicator.indicator(this.loadingIndicatorElement.nativeElement)
            : null;

        if (indicator) {
            indicator.start();
        }

        this.aiService.getProgressAnalysis(this.projectId, { useCache, retry: true })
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
            (data: ProgressAnalysisResult) => {
                this.result = data;
                    this.error = null;
            },
                (err: Error) => {
                    this.error = err.message || 'Falha ao carregar análise de progresso.';
                    this.result = null;
                }
            );
    }

    retry(): void {
        this.loadAnalysis(false); // Força recarregar sem cache
    }

    getStatusLabel(status: string): string {
        const labels: { [key: string]: string } = {
            'on_track': 'No Prazo',
            'at_risk': 'Em Risco',
            'delayed': 'Atrasado'
        };
        return labels[status] || status;
    }

    getMilestoneStatusLabel(status: string): string {
        const labels: { [key: string]: string } = {
            'completed': '✓ Concluído',
            'in_progress': '⏳ Em Progresso',
            'pending': '⏸ Pendente'
        };
        return labels[status] || status;
    }
}

