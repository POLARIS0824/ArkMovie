import { HistoryRecord, HistoryStorage, MovieSummary, readableError } from '../model/MovieModels';

@ObservedV2
export class HistoryViewModel {
  @Trace records: HistoryRecord[] = [];
  @Trace loading: boolean = false;
  @Trace clearing: boolean = false;
  @Trace error: string = '';
  private storage: HistoryStorage;
  private generation: number = 0;
  private lastViewedAt: number = 0;

  constructor(storage: HistoryStorage) {
    this.storage = storage;
  }

  async refresh(): Promise<void> {
    const generation = ++this.generation;
    this.loading = true;
    this.error = '';
    try {
      const records = await this.storage.all();
      if (generation === this.generation) {
        this.records = records;
        if (records.length > 0) {
          this.lastViewedAt = Math.max(this.lastViewedAt, records[0].viewedAt);
        }
      }
    } catch (_) {
      if (generation === this.generation) {
        this.error = '浏览记录读取失败，请点击重试。';
      }
    } finally {
      if (generation === this.generation) {
        this.loading = false;
      }
    }
  }

  async record(movie: MovieSummary): Promise<void> {
    // Even two clicks in the same millisecond have a deterministic, newest-first order.
    const viewedAt = Math.max(Date.now(), this.lastViewedAt + 1);
    this.lastViewedAt = viewedAt;
    try {
      await this.storage.record(movie, viewedAt);
    } catch (error) {
      this.error = readableError(error as Error, '浏览记录保存失败。');
      throw new Error('浏览记录保存失败，请检查设备存储空间。');
    }
  }

  async clear(): Promise<void> {
    if (this.clearing) {
      return;
    }
    this.clearing = true;
    ++this.generation;
    try {
      await this.storage.clear();
      await this.refresh();
    } catch (_) {
      this.error = '清空失败，请稍后重试。';
    } finally {
      this.clearing = false;
    }
  }
}
