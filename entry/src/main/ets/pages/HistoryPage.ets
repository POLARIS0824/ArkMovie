import { MovieTheme } from '../common/MovieTheme';
import { WindowInsets } from '../common/WindowInsets';
import { RESULT_COLUMNS } from '../common/Layout';
import { MovieCard } from '../components/MovieCard';
import { StatePanel } from '../components/StatePanel';
import { HistoryStore } from '../data/HistoryStore';
import { formatViewedAt, HistoryRecord, MovieSummary } from '../model/MovieModels';
import { HistoryViewModel } from '../viewmodel/HistoryViewModel';

@ComponentV2
export struct HistoryPage {
  @Param vm: HistoryViewModel = new HistoryViewModel(new HistoryStore());
  @Event onMovieClick: (movie: MovieSummary) => void = (_: MovieSummary) => {};
  @Event onGoSearch: () => void = () => {};
  @Param wide: boolean = false;
  @Local private topInset: number = 0;

  aboutToAppear(): void {
    this.topInset = this.getUIContext().px2vp(WindowInsets.topPx);
  }

  private chunkRecords(records: HistoryRecord[]): HistoryRecord[][] {
    const rows: HistoryRecord[][] = [];
    for (let i = 0; i < records.length; i += RESULT_COLUMNS) {
      rows.push(records.slice(i, i + RESULT_COLUMNS));
    }
    return rows;
  }

  private confirmClear(): void {
    this.getUIContext().getPromptAction().showDialog({
      title: '清空浏览记录？', message: '这台设备上的浏览记录将被删除，清空后无法恢复。',
      buttons: [{ text: '取消', color: MovieTheme.accent }, { text: '清空', color: MovieTheme.danger }]
    }).then((result) => {
      if (result.index === 1) {
        this.vm.clear();
      }
    }).catch(() => {});
  }

  // Sticky group header: keeps the clear action reachable while the list scrolls.
  @Builder
  topBar() {
    Row() {
      Text('你的电影足迹').fontSize(15).fontWeight(FontWeight.Medium).fontColor(MovieTheme.secondary)
      Blank()
      if (this.vm.records.length > 0) {
        Button(this.vm.clearing ? '清空中…' : '清空', { type: ButtonType.Normal })
          .fontSize(14).fontColor(MovieTheme.accent).backgroundColor(Color.Transparent)
          .height(32).padding({ left: 12, right: 0 }).enabled(!this.vm.clearing)
          .onClick(() => this.confirmClear()).id('clear-history')
      }
    }
    .width('100%')
    .padding({ left: 20, right: 20, top: this.topInset + 12, bottom: 10 })
    .backgroundColor(MovieTheme.background)
  }

  @Builder
  sectionHeader() {
    Row() {
      Text('最近浏览').fontSize(19).fontWeight(FontWeight.Bold).fontColor(MovieTheme.text)
      Blank()
      Text('共 ' + this.vm.records.length + ' 部').fontSize(12).fontColor(MovieTheme.secondary)
    }
    .width('100%')
    .padding({ left: 20, right: 20, top: 6, bottom: 12 })
  }

  build() {
    List({ space: 0 }) {
      ListItemGroup({ header: this.topBar() }) {
        if (this.vm.error) {
          ListItem() {
            Column() {
              StatePanel({ title: '暂时无法读取', message: this.vm.error, actionText: '重试',
                onAction: () => { this.vm.refresh(); } })
            }.width('100%').height(420)
          }
        } else if (this.vm.loading && this.vm.records.length === 0) {
          ListItem() {
            Column() {
              StatePanel({ title: '正在读取记录', message: '稍等片刻', loading: true })
            }.width('100%').height(420)
          }
        } else if (this.vm.records.length === 0) {
          ListItem() {
            Column() {
              StatePanel({ title: '还没有浏览记录', message: '打开一部电影的详情，它就会出现在这里。',
                actionText: '去搜索', onAction: () => this.onGoSearch() })
            }.width('100%').height(420)
          }
        } else {
          ListItem() {
            this.sectionHeader()
          }
          if (this.wide) {
            Repeat<HistoryRecord[]>(this.chunkRecords(this.vm.records))
              .each((row: RepeatItem<HistoryRecord[]>) => {
                ListItem() {
                  Row({ space: 12 }) {
                    ForEach(row.item, (record: HistoryRecord) => {
                      Column() {
                        MovieCard({ movie: record, caption: formatViewedAt(record.viewedAt), scope: 'history',
                          standalone: true, onOpen: this.onMovieClick })
                      }.layoutWeight(1)
                    }, (record: HistoryRecord) => record.imdbID + '-' + record.viewedAt)
                    if (row.item.length < RESULT_COLUMNS) {
                      Blank().layoutWeight(1)
                    }
                  }
                  .width('100%')
                  .padding({ left: 20, right: 20, bottom: 12 })
                  .alignItems(VerticalAlign.Top)
                }
              })
              .key((row: HistoryRecord[]) => row.map((record: HistoryRecord) =>
                record.imdbID + '-' + record.viewedAt).join('|'))
              .virtualScroll()
          } else {
            Repeat<HistoryRecord>(this.vm.records)
              .each((item: RepeatItem<HistoryRecord>) => {
                ListItem() {
                  MovieCard({ movie: item.item, caption: formatViewedAt(item.item.viewedAt), scope: 'history',
                    first: item.index === 0, last: item.index === this.vm.records.length - 1,
                    onOpen: this.onMovieClick })
                }.padding({ left: 20, right: 20 })
              })
              .key((record: HistoryRecord) => record.imdbID + '-' + record.viewedAt)
              .virtualScroll()
          }
          ListItem() {
            Text('最近浏览优先 · 记录仅保存在本机').fontSize(12).fontColor(MovieTheme.secondary)
              .textAlign(TextAlign.Center).width('100%').padding({ left: 20, right: 20, top: 20, bottom: 26 })
          }
        }
      }
    }
    .width('100%').height('100%')
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP])
    .backgroundColor(MovieTheme.background)
    .scrollBar(this.wide ? BarState.Auto : BarState.Off)
    .sticky(StickyStyle.Header)
    .id('history-list')
  }
}
