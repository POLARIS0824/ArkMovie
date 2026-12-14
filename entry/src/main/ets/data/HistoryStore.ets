import { common } from '@kit.AbilityKit';
import { relationalStore } from '@kit.ArkData';
import { HistoryRecord, HistoryStorage, MovieSummary } from '../model/MovieModels';

const TABLE: string = 'movie_history';

export class HistoryStore implements HistoryStorage {
  private database: Promise<relationalStore.RdbStore> | undefined = undefined;
  private writes: Promise<void> = Promise.resolve();

  async initialize(context: common.Context): Promise<void> {
    if (!this.database) {
      this.database = this.open(context);
    }
    try {
      await this.database;
    } catch (error) {
      this.database = undefined;
      throw new Error('浏览记录数据库初始化失败。');
    }
  }

  private async open(context: common.Context): Promise<relationalStore.RdbStore> {
    const config: relationalStore.StoreConfig = {
      name: 'arkmovie.db',
      securityLevel: relationalStore.SecurityLevel.S1
    };
    try {
      const database = await relationalStore.getRdbStore(context, config);
      await database.executeSql(`CREATE TABLE IF NOT EXISTS ${TABLE} (
        imdb_id TEXT PRIMARY KEY NOT NULL,
        title TEXT NOT NULL,
        year TEXT NOT NULL,
        poster TEXT NOT NULL,
        media_type TEXT NOT NULL,
        viewed_at INTEGER NOT NULL)`);
      await database.executeSql(`CREATE INDEX IF NOT EXISTS history_viewed_at ON ${TABLE}(viewed_at DESC)`);
      return database;
    } catch (_) {
      throw new Error('无法打开浏览记录数据库，请检查设备存储空间。');
    }
  }

  private async getDatabase(): Promise<relationalStore.RdbStore> {
    if (!this.database) {
      throw new Error('浏览记录尚未初始化，请重新打开应用。');
    }
    return this.database;
  }

  record(movie: MovieSummary, viewedAt: number): Promise<void> {
    // Serialize writes so a fast second tap or clear cannot overtake the first write.
    const operation = this.writes.then(async () => {
      const database = await this.getDatabase();
      const values: relationalStore.ValuesBucket = {
        'imdb_id': movie.imdbID,
        'title': movie.title,
        'year': movie.year,
        'poster': movie.poster,
        'media_type': movie.type,
        'viewed_at': viewedAt
      };
      try {
        await database.insert(TABLE, values, relationalStore.ConflictResolution.ON_CONFLICT_REPLACE);
      } catch (_) {
        throw new Error('浏览记录写入失败。');
      }
    });
    this.writes = operation.catch(() => {});
    return operation;
  }

  async all(): Promise<HistoryRecord[]> {
    await this.writes;
    const database = await this.getDatabase();
    const records: HistoryRecord[] = [];
    try {
      const rows = await database.querySql(`SELECT * FROM ${TABLE} ORDER BY viewed_at DESC, imdb_id ASC`);
      try {
        while (rows.goToNextRow()) {
          const movie = new MovieSummary(rows.getString(rows.getColumnIndex('imdb_id')),
            rows.getString(rows.getColumnIndex('title')), rows.getString(rows.getColumnIndex('year')),
            rows.getString(rows.getColumnIndex('poster')), rows.getString(rows.getColumnIndex('media_type')));
          records.push(new HistoryRecord(movie, rows.getLong(rows.getColumnIndex('viewed_at'))));
        }
      } finally {
        rows.close();
      }
    } catch (_) {
      throw new Error('浏览记录查询失败。');
    }
    return records;
  }

  clear(): Promise<void> {
    const operation = this.writes.then(async () => {
      const database = await this.getDatabase();
      try {
        await database.executeSql(`DELETE FROM ${TABLE}`);
      } catch (_) {
        throw new Error('清空浏览记录失败。');
      }
    });
    this.writes = operation.catch(() => {});
    return operation;
  }
}
