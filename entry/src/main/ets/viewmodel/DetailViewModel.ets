import { MovieDetail, MovieSource, readableError } from '../model/MovieModels';

@ObservedV2
export class DetailViewModel {
  @Trace detail: MovieDetail | undefined = undefined;
  @Trace loading: boolean = false;
  @Trace error: string = '';
  private source: MovieSource;
  private generation: number = 0;

  constructor(source: MovieSource) {
    this.source = source;
  }

  async load(imdbID: string): Promise<void> {
    const generation = ++this.generation;
    this.detail = undefined;
    this.loading = true;
    this.error = '';
    try {
      const detail = await this.source.detail(imdbID);
      if (generation === this.generation) {
        this.detail = detail;
      }
    } catch (error) {
      if (generation === this.generation) {
        this.error = readableError(error as Error, '影片详情加载失败。');
      }
    } finally {
      if (generation === this.generation) {
        this.loading = false;
      }
    }
  }

  dispose(): void {
    ++this.generation;
  }
}
