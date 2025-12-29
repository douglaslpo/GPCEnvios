import { Injectable } from '@angular/core';
import { HttpClient, HttpParams, HttpErrorResponse } from '@angular/common/http';
import { Observable, throwError, timer } from 'rxjs';
import { retryWhen, delay, take, timeout, catchError, shareReplay } from 'rxjs/operators';
import { mergeMap } from 'rxjs/operators';
import { HalResourceNotificationService } from 'core-app/features/hal/services/hal-resource-notification.service';

export interface RiskAnalysisResult {
  risk_score: number;
  risk_level: 'low' | 'medium' | 'high';
  summary: string;
  key_risks: string[];
  recommendations: string[];
  mitigation_strategies?: string[];
}

export interface TaskSuggestion {
  subject: string;
  description: string;
  priority: 'low' | 'normal' | 'high';
  estimated_hours: number;
  reason: string;
}

export interface TaskSuggestionResult {
  suggestions: TaskSuggestion[];
  summary: string;
}

export interface ProgressAnalysisResult {
  progress_score: number;
  status: 'on_track' | 'at_risk' | 'delayed';
  summary: string;
  milestones: Array<{
    name: string;
    status: 'completed' | 'in_progress' | 'pending';
    completion_date: string | null;
  }>;
  recommendations: string[];
  bottlenecks: string[];
}

export interface AiConfig {
  enabled: boolean;
  ollama_url: string;
  ollama_model: string;
  cache_enabled: boolean;
  cache_ttl: number;
  health_check: boolean;
}

export interface AiServiceOptions {
  useCache?: boolean;
  retry?: boolean;
  retryCount?: number;
  timeout?: number;
}

@Injectable({
  providedIn: 'root'
})
export class AiService {
  private readonly apiUrl = '/ai_core/suggestions';
  private readonly configUrl = '/ai_core/config';
  private readonly defaultTimeout = 30000; // 30 segundos
  private readonly defaultRetryCount = 2;

  constructor(
    private http: HttpClient,
    private notificationService: HalResourceNotificationService
  ) { }

  getRiskAnalysis(projectId: string, options: AiServiceOptions = {}): Observable<RiskAnalysisResult> {
    const params = new HttpParams()
      .set('project_id', projectId)
      .set('type', 'risk')
      .set('cache', String(options.useCache ?? true));

    return this.http.get<RiskAnalysisResult>(this.apiUrl, { params })
      .pipe(
        this.configureRetry(options),
        timeout(options.timeout ?? this.defaultTimeout),
        catchError((error) => this.handleError(error, 'carregar análise de riscos')),
        shareReplay(1)
      );
  }

  getTaskSuggestions(
    projectId: string,
    workPackageId?: string,
    options: AiServiceOptions = {}
  ): Observable<TaskSuggestionResult> {
    let params = new HttpParams()
      .set('project_id', projectId)
      .set('type', 'task_suggestion')
      .set('cache', String(options.useCache ?? true));

    if (workPackageId) {
      params = params.set('work_package_id', workPackageId);
    }

    return this.http.get<TaskSuggestionResult>(this.apiUrl, { params })
      .pipe(
        this.configureRetry(options),
        timeout(options.timeout ?? this.defaultTimeout),
        catchError((error) => this.handleError(error, 'carregar sugestões de tarefas')),
        shareReplay(1)
      );
  }

  getProgressAnalysis(projectId: string, options: AiServiceOptions = {}): Observable<ProgressAnalysisResult> {
    const params = new HttpParams()
      .set('project_id', projectId)
      .set('type', 'progress')
      .set('cache', String(options.useCache ?? true));

    return this.http.get<ProgressAnalysisResult>(this.apiUrl, { params })
      .pipe(
        this.configureRetry(options),
        timeout(options.timeout ?? this.defaultTimeout),
        catchError((error) => this.handleError(error, 'carregar análise de progresso')),
        shareReplay(1)
      );
  }

  getConfig(): Observable<AiConfig> {
    return this.http.get<AiConfig>(this.configUrl)
      .pipe(
        timeout(5000),
        catchError((error) => this.handleError(error, 'carregar configuração')),
        shareReplay(1)
      );
  }

  updateConfig(config: Partial<AiConfig>): Observable<{ status: string; message: string }> {
    return this.http.put<{ status: string; message: string }>(this.configUrl, config)
      .pipe(
        timeout(10000),
        catchError((error) => this.handleError(error, 'atualizar configuração'))
      );
  }

  private configureRetry<T>(options: AiServiceOptions) {
    return (source: Observable<T>) => {
      if (options.retry !== false) {
        const retryCount = options.retryCount ?? this.defaultRetryCount;
        return source.pipe(
          retryWhen((errors: Observable<any>) => {
            return errors.pipe(
              mergeMap((error: any, index: number) => {
                if (index < retryCount) {
                  // Exponential backoff: 1s, 2s, 4s
                  const delayMs = Math.min(1000 * Math.pow(2, index), 4000);
                  return timer(delayMs);
                }
                return throwError(() => error);
              })
            );
          })
        );
      }
      return source;
    };
  }

  private handleError(error: HttpErrorResponse | Error, operation: string): Observable<never> {
    let errorMessage = `Erro ao ${operation}.`;

    if (error instanceof HttpErrorResponse) {
      if (error.error?.message) {
        errorMessage = error.error.message;
      } else if (error.status === 0) {
        errorMessage = `Não foi possível conectar ao servidor. Verifique sua conexão.`;
      } else if (error.status >= 500) {
        errorMessage = `Erro no servidor (${error.status}). Tente novamente mais tarde.`;
      } else if (error.status === 403) {
        errorMessage = `Você não tem permissão para ${operation}.`;
      } else if (error.status === 404) {
        errorMessage = `Recurso não encontrado.`;
      }
    } else if (error instanceof Error) {
      errorMessage = error.message;
    }

    // Usar HalResourceNotificationService para notificações consistentes
    if (this.notificationService) {
      this.notificationService.handleRawError(error);
    } else {
      console.error(`[AiService] ${errorMessage}`, error);
    }

    return throwError(() => new Error(errorMessage));
  }
}
