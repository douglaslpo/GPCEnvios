import { Component, Input, OnInit, ChangeDetectionStrategy, ViewChild, ElementRef } from '@angular/core';
import { AiService, RiskAnalysisResult } from '../../services/ai.service';
import { LoadingIndicatorService } from 'core-app/core/loading-indicator/loading-indicator.service';
import { UntilDestroyedMixin } from 'core-app/shared/helpers/angular/until-destroyed.mixin';
import { finalize } from 'rxjs/operators';

@Component({
    selector: 'op-risk-analysis',
    templateUrl: './risk-analysis.component.html',
    styleUrls: ['./risk-analysis.component.sass'],
    changeDetection: ChangeDetectionStrategy.OnPush
})
export class RiskAnalysisComponent extends UntilDestroyedMixin implements OnInit {
    @Input() projectId: string;
    @ViewChild('loadingIndicator', { static: true }) loadingIndicatorElement: ElementRef;

    result: RiskAnalysisResult | null = null;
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

        this.aiService.getRiskAnalysis(this.projectId, { useCache, retry: true })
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
            (data: RiskAnalysisResult) => {
                this.result = data;
                    this.error = null;
            },
                (err: Error) => {
                    this.error = err.message || 'Falha ao carregar análise de riscos.';
                    this.result = null;
            }
        );
    }

    retry(): void {
        this.loadAnalysis(false); // Força recarregar sem cache
    }

    getRiskStatusClass(): string {
        if (!this.result) return '';
        return `risk-${this.result.risk_level.toLowerCase()}`;
    }
}
