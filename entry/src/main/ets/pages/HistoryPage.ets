import { MovieTheme } from '../common/MovieTheme';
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

  build() {
    Column() {
      Row() {
        Text('你的电影足迹').fontSize(13).fontWeight(FontWeight.Medium).fontColor(MovieTheme.secondary)
        Blank()
        if (this.vm.records.length > 0) {
          Button(this.vm.clearing ? '清空中…' : '清空', { type: ButtonType.Normal })
            .fontSize(14).fontColor(MovieTheme.accent).backgroundColor(Color.Transparent)
            .height(32).padding({ left: 12, right: 0 }).enabled(!this.vm.clearing)
            .onClick(() => this.confirmClear()).id('clear-history')
        }
      }.width('100%').margin({ bottom: 6 })
      Text('浏览记录').fontSize(34).fontWeight(FontWeight.Bold).fontColor(MovieTheme.text)
        .width('100%').margin({ bottom: 24 })
      if (this.vm.error) {
        StatePanel({ title: '暂时无法读取', message: this.vm.error, actionText: '重试',
          onAction: () => { this.vm.refresh(); } }).layoutWeight(1)
      } else if (this.vm.loading && this.vm.records.length === 0) {
        StatePanel({ title: '正在读取记录', message: '稍等片刻', loading: true }).layoutWeight(1)
      } else if (this.vm.records.length === 0) {
        StatePanel({ title: '还没有浏览记录', message: '打开一部电影的详情，它就会出现在这里。',
          actionText: '去搜索', onAction: () => this.onGoSearch() }).layoutWeight(1)
      } else {
        Row() {
          Text('最近浏览').fontSize(19).fontWeight(FontWeight.Bold).fontColor(MovieTheme.text)
          Blank()
          Text('共 ' + this.vm.records.length + ' 部').fontSize(12).fontColor(MovieTheme.secondary)
        }.width('100%').margin({ bottom: 12 })
        List({ space: 0 }) {
          Repeat<HistoryRecord>(this.vm.records)
            .each((item: RepeatItem<HistoryRecord>) => {
              ListItem() {
                MovieCard({ movie: item.item, caption: formatViewedAt(item.item.viewedAt), scope: 'history',
                  first: item.index === 0, last: item.index === this.vm.records.length - 1,
                  onOpen: this.onMovieClick })
              }
            })
            .key((record: HistoryRecord) => record.imdbID + '-' + record.viewedAt)
            .virtualScroll()
          ListItem() {
            Text('最近浏览优先 · 记录仅保存在本机').fontSize(12).fontColor(MovieTheme.secondary)
              .textAlign(TextAlign.Center).width('100%').padding({ top: 20, bottom: 26 })
          }
        }.width('100%').layoutWeight(1).scrollBar(BarState.Off).id('history-list')
      }
    }.width('100%').height('100%').padding({ left: 20, right: 20, top: 15 })
    .backgroundColor(MovieTheme.background)
  }
}
