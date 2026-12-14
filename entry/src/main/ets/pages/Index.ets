import BuildProfile from 'BuildProfile';
import { MovieTheme } from '../common/MovieTheme';
import { HistoryStore } from '../data/HistoryStore';
import { OmdbClient } from '../data/OmdbClient';
import { MovieSummary } from '../model/MovieModels';
import { HistoryViewModel } from '../viewmodel/HistoryViewModel';
import { SearchViewModel } from '../viewmodel/SearchViewModel';
import { DetailPage } from './DetailPage';
import { HistoryPage } from './HistoryPage';
import { SearchPage } from './SearchPage';

@Entry
@ComponentV2
struct Index {
  private searchPaths: NavPathStack = new NavPathStack();
  private historyPaths: NavPathStack = new NavPathStack();
  private tabs: TabsController = new TabsController();
  private historyStore: HistoryStore = new HistoryStore();
  @Local searchVm: SearchViewModel = new SearchViewModel(new OmdbClient(BuildProfile.OMDB_API_KEY));
  @Local historyVm: HistoryViewModel = new HistoryViewModel(this.historyStore);

  aboutToAppear(): void {
    this.prepareHistory();
  }

  aboutToDisappear(): void {
    this.searchVm.dispose();
  }

  private async prepareHistory(): Promise<void> {
    const context = this.getUIContext().getHostContext();
    if (!context) {
      this.historyVm.error = '无法获取应用存储，请重新打开应用。';
      return;
    }
    try {
      await this.historyStore.initialize(context);
      await this.historyVm.refresh();
    } catch (_) {
      this.historyVm.error = '浏览记录初始化失败，请重新打开应用。';
    }
  }

  private openMovie(movie: MovieSummary, fromHistory: boolean): void {
    this.historyVm.record(movie).then(() => {
      this.historyVm.refresh();
    }).catch(() => {
      this.getUIContext().getPromptAction().showToast({ message: '本次浏览记录保存失败，请检查设备存储。' });
    });
    this.getUIContext().animateTo({ duration: 320, curve: Curve.EaseInOut }, () => {
      (fromHistory ? this.historyPaths : this.searchPaths).pushPathByName('detail', movie, false);
    });
  }

  private closeMovie(paths: NavPathStack): void {
    this.getUIContext().animateTo({ duration: 320, curve: Curve.EaseInOut }, () => {
      paths.pop(false);
    });
  }

  @Builder
  searchDestination(name: string, param: Object) {
    if (name === 'detail') {
      DetailPage({ movie: param as MovieSummary, backTitle: '搜索', scope: 'search',
        onBack: () => { this.closeMovie(this.searchPaths); } })
    }
  }

  @Builder
  historyDestination(name: string, param: Object) {
    if (name === 'detail') {
      DetailPage({ movie: param as MovieSummary, backTitle: '浏览记录', scope: 'history',
        onBack: () => { this.closeMovie(this.historyPaths); } })
    }
  }

  build() {
    Tabs({ barPosition: BarPosition.End, controller: this.tabs }) {
      TabContent() {
        Navigation(this.searchPaths) {
          SearchPage({ vm: this.searchVm,
            onMovieClick: (movie: MovieSummary) => this.openMovie(movie, false) })
        }
        .navDestination(this.searchDestination)
        .mode(NavigationMode.Stack).hideTitleBar(true).hideToolBar(true)
        .backgroundColor(MovieTheme.background).width('100%').height('100%')
      }.tabBar(new BottomTabBarStyle($r('app.media.ic_search'), '搜索'))
      TabContent() {
        Navigation(this.historyPaths) {
          HistoryPage({ vm: this.historyVm,
            onMovieClick: (movie: MovieSummary) => this.openMovie(movie, true),
            onGoSearch: () => { this.tabs.changeIndex(0); } })
        }
        .navDestination(this.historyDestination)
        .mode(NavigationMode.Stack).hideTitleBar(true).hideToolBar(true)
        .backgroundColor(MovieTheme.background).width('100%').height('100%')
      }.tabBar(new BottomTabBarStyle($r('app.media.ic_history'), '浏览记录'))
    }
    .scrollable(false)
    .animationDuration(180)
    .onChange((index: number) => {
      if (index === 1) {
        this.historyVm.refresh();
      }
    })
    .width('100%').height('100%').backgroundColor(MovieTheme.background)
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
  }
}
