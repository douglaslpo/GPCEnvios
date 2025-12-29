import { NgModule } from '@angular/core';
import { CommonModule } from '@angular/common';
import { HttpClientModule } from '@angular/common/http';
import { UIRouterModule } from '@uirouter/angular';
import { RiskAnalysisComponent } from './components/risk-analysis/risk-analysis.component';
import { ProgressAnalysisComponent } from './components/progress-analysis/progress-analysis.component';
import { TaskSuggestionsComponent } from './components/task-suggestions/task-suggestions.component';
import { AiService } from './services/ai.service';
import { AiCorePageComponent } from './ai-core-page.component';
import { AI_CORE_ROUTES } from './ai-core.routes';
import { OpenprojectWorkPackagesModule } from 'core-app/features/work-packages/openproject-work-packages.module';
import { OpenprojectHalModule } from 'core-app/features/hal/openproject-hal.module';

@NgModule({
    declarations: [
        RiskAnalysisComponent,
        ProgressAnalysisComponent,
        TaskSuggestionsComponent,
        AiCorePageComponent
    ],
    imports: [
        CommonModule,
        HttpClientModule,
        UIRouterModule.forChild({ states: AI_CORE_ROUTES }),
        OpenprojectHalModule,
        OpenprojectWorkPackagesModule
    ],
    exports: [
        RiskAnalysisComponent,
        ProgressAnalysisComponent,
        TaskSuggestionsComponent
    ],
    providers: [
        AiService
    ]
})
export class AiCoreModule { }
