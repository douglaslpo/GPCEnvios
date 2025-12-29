import { Ng2StateDeclaration } from '@uirouter/angular';
import { AiCorePageComponent } from './ai-core-page.component';

export const AI_CORE_ROUTES: Ng2StateDeclaration[] = [
    {
        name: 'ai_core',
        url: '', // Relative to parent (optional_project)
        component: AiCorePageComponent,
        data: {
            menuItem: 'ai_suggestions'
        }
    }
];
