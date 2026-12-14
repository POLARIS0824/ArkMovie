import { MAX_SEARCH_PAGE, MovieSource, MovieSummary, readableError } from '../model/MovieModels';
import {
  PageDone,
  PageFailed,
  PageIdle,
  PageLoading,
  PageState,
  SearchEmpty,
  SearchFailed,
  SearchIdle,
  SearchLoading,
  SearchReady,
  SearchState
} from '../model/SearchState';

const SEARCH_DEBOUNCE_MS: number = 450;

@ObservedV2
export class SearchViewModel {
  @Trace input: string = '';
  @Trace keyword: string = '';
  @Trace state: SearchState = new SearchIdle();
  @Trace pageState: PageState = new PageIdle();
  @Trace page: number = 0;
  private source: MovieSource;
  private generation: number = 0;
  private debounceTimer: number = -1;

  constructor(source: MovieSource) {
    this.source = source;
  }

  @Computed
  get resultMovies(): MovieSummary[] {
    const state = this.state;
    return state instanceof SearchReady ? state.movies : [];
  }

  @Computed
  get loadedSummary(): string {
    const state = this.state;
    return state instanceof SearchReady ? `已加载 ${state.movies.length} / ${state.total} 部` : '';
  }

  @Computed
  get pageDoneHint(): string {
    const state = this.state;
    if (!(state instanceof SearchReady)) {
      return '';
    }
    return this.page >= MAX_SEARCH_PAGE && state.movies.length < state.total ?
      '已达分页上限，试试更具体的片名' : '没有更多结果了';
  }

  @Monitor('input')
  onInputChanged(): void {
    this.cancelPendingSearch();
    if (this.input.trim() === this.keyword) {
      return;
    }
    this.debounceTimer = setTimeout(() => {
      this.debounceTimer = -1;
      this.run(this.input);
    }, SEARCH_DEBOUNCE_MS);
  }

  async search(value: string): Promise<void> {
    this.cancelPendingSearch();
    this.keyword = value.trim();
    this.input = value;
    await this.run(value);
  }

  async loadMore(): Promise<void> {
    const ready = this.state;
    const pageState = this.pageState;
    if (!(ready instanceof SearchReady) || pageState instanceof PageLoading || pageState instanceof PageDone ||
      this.page >= MAX_SEARCH_PAGE) {
      return;
    }
    const generation = this.generation;
    const nextPage = this.page + 1;
    const keyword = this.keyword;
    this.pageState = new PageLoading();
    try {
      const result = await this.source.search(keyword, nextPage);
      if (generation !== this.generation) {
        return;
      }
      const movies = this.merge(ready.movies, result.movies);
      this.page = nextPage;
      this.state = new SearchReady(movies, result.total);
      const hasMore = movies.length > ready.movies.length && movies.length < result.total &&
        nextPage < MAX_SEARCH_PAGE;
      this.pageState = hasMore ? new PageIdle() : new PageDone();
    } catch (error) {
      if (generation === this.generation) {
        this.pageState = new PageFailed(readableError(error as Error, '下一页加载失败，请重试。'));
      }
    }
  }

  dispose(): void {
    this.cancelPendingSearch();
    ++this.generation;
  }

  private async run(value: string): Promise<void> {
    const generation = ++this.generation;
    const keyword = value.trim();
    this.keyword = keyword;
    this.page = 0;
    this.pageState = new PageIdle();
    if (keyword.length === 0) {
      this.state = new SearchIdle();
      return;
    }
    this.state = new SearchLoading();
    try {
      const result = await this.source.search(keyword, 1);
      if (generation !== this.generation) {
        return;
      }
      this.page = 1;
      this.state = result.movies.length === 0 ? new SearchEmpty() : new SearchReady(result.movies, result.total);
      const hasMore = result.movies.length > 0 && result.movies.length < result.total;
      this.pageState = hasMore ? new PageIdle() : new PageDone();
    } catch (error) {
      if (generation === this.generation) {
        this.state = new SearchFailed(readableError(error as Error, '搜索失败，请重试。'));
      }
    }
  }

  private merge(current: MovieSummary[], additions: MovieSummary[]): MovieSummary[] {
    const ids = new Set<string>(current.map((movie: MovieSummary) => movie.imdbID));
    const unique: MovieSummary[] = [];
    for (const movie of additions) {
      if (!ids.has(movie.imdbID)) {
        ids.add(movie.imdbID);
        unique.push(movie);
      }
    }
    return current.concat(unique);
  }

  private cancelPendingSearch(): void {
    if (this.debounceTimer !== -1) {
      clearTimeout(this.debounceTimer);
      this.debounceTimer = -1;
    }
  }
}
