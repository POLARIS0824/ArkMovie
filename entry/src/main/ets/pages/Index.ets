import BuildProfile from 'BuildProfile';
import {
  DESKTOP_CONTENT_MAX_WIDTH,
  DESKTOP_SIDEBAR_WIDTH,
  WIDE_BREAKPOINT_VP,
  widthToVp
} from '../common/Layout';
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
  @Local currentIndex: number = 0;
  @Local isWide: boolean = false;
  @Local hoveredTab: number = -1;

  aboutToAppear(): void {
    this.prepareHistory();
    this.searchPaths.pushPath({ name: 'searchHome' });
    this.historyPaths.pushPath({ name: 'historyHome' });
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
      (fromHistory ? this.historyPaths : this.searchPaths).pushPath({ name: 'detail', param: movie }, false);
    });
  }

  private closeMovie(paths: NavPathStack): void {
    this.getUIContext().animateTo({ duration: 320, curve: Curve.EaseInOut }, () => {
      paths.pop(false);
    });
  }

  private selectTab(index: number): void {
    this.currentIndex = index;
    this.tabs.changeIndex(index);
  }

  private applyWidth(area: Area): void {
    const nextWide = widthToVp(area.width) >= WIDE_BREAKPOINT_VP;
    if (nextWide !== this.isWide) {
      this.isWide = nextWide;
      this.hoveredTab = -1;
    }
  }

  @Builder
  desktopSidebar() {
    Column() {
      Row({ space: 10 }) {
        Image($r('app.media.ic_film'))
          .fillColor(MovieTheme.accent)
          .width(34).height(34).padding(8)
          .backgroundColor(MovieTheme.accentSoft).borderRadius(10)
        Column({ space: 2 }) {
          Text('ArkMovie').fontSize(17).fontWeight(FontWeight.Bold).fontColor(MovieTheme.text)
          Text('电影搜索与浏览').fontSize(11).fontColor(MovieTheme.secondary)
        }.alignItems(HorizontalAlign.Start)
      }
      .width('100%')
      .padding({ left: 4, right: 4 })
      Divider().strokeWidth(0.5).color(MovieTheme.separator).margin({ top: 18, bottom: 12 })
      this.sidebarItem(0, $r('app.media.ic_search'), '搜索')
      this.sidebarItem(1, $r('app.media.ic_history'), '浏览记录')
      Blank()
      Text('影片资料来自 OMDb').fontSize(11).fontColor(MovieTheme.tertiary).padding({ left: 6 })
    }
    .width('100%')
    .height('100%')
    .alignItems(HorizontalAlign.Start)
    .padding({ left: 14, right: 14, top: 22, bottom: 20 })
    .backgroundColor(MovieTheme.surface)
  }

  @Builder
  sidebarItem(index: number, icon: Resource, title: string) {
    Row({ space: 12 }) {
      Image(icon)
        .fillColor(this.currentIndex === index ? MovieTheme.accent : MovieTheme.secondary)
        .width(21).height(21)
      Text(title)
        .fontSize(15)
        .fontWeight(this.currentIndex === index ? FontWeight.Medium : FontWeight.Regular)
        .fontColor(this.currentIndex === index ? MovieTheme.accent : MovieTheme.text)
      Blank()
      if (index === 1 && this.historyVm.records.length > 0) {
        Text(String(this.historyVm.records.length))
          .fontSize(11).fontWeight(FontWeight.Medium)
          .fontColor(this.currentIndex === index ? MovieTheme.accent : MovieTheme.secondary)
          .backgroundColor(this.currentIndex === index ? Color.Transparent : MovieTheme.elevated)
          .padding({ left: 7, right: 7, top: 2, bottom: 2 })
          .borderRadius(9)
      }
    }
    .width('100%')
    .height(44)
    .padding({ left: 14, right: 12 })
    .margin({ bottom: 4 })
    .borderRadius(12)
    .backgroundColor(this.currentIndex === index ? MovieTheme.accentSoft :
      (this.hoveredTab === index ? MovieTheme.elevated : Color.Transparent))
    .onHover((isHover: boolean) => {
      if (isHover) {
        this.hoveredTab = index;
      } else if (this.hoveredTab === index) {
        this.hoveredTab = -1;
      }
    })
    .onClick(() => this.selectTab(index))
    .id('sidebar-tab-' + index)
    .accessibilityText(title)
  }

  @Builder
  bottomTabItem(index: number, icon: Resource, title: string) {
    Column({ space: 3 }) {
      Image(icon)
        .fillColor(this.currentIndex === index ? MovieTheme.accent : MovieTheme.secondary)
        .width(24).height(24)
      Text(title)
        .fontSize(11)
        .fontWeight(this.currentIndex === index ? FontWeight.Medium : FontWeight.Regular)
        .fontColor(this.currentIndex === index ? MovieTheme.accent : MovieTheme.secondary)
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .onClick(() => this.selectTab(index))
    .id('tab-' + index)
    .accessibilityText(title)
  }

  @Builder
  searchDestination(name: string, param: Object) {
    if (name === 'searchHome') {
      NavDestination() {
        SearchPage({ vm: this.searchVm, wide: this.isWide,
          onMovieClick: (movie: MovieSummary) => this.openMovie(movie, false) })
      }
      .hideTitleBar(true).backgroundColor(MovieTheme.background)
        .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
    } else if (name === 'detail') {
      DetailPage({ movie: param as MovieSummary, backTitle: '搜索', scope: 'search', wide: this.isWide,
        onBack: () => { this.closeMovie(this.searchPaths); } })
    }
  }

  @Builder
  historyDestination(name: string, param: Object) {
    if (name === 'historyHome') {
      NavDestination() {
        HistoryPage({ vm: this.historyVm, wide: this.isWide,
          onMovieClick: (movie: MovieSummary) => this.openMovie(movie, true),
          onGoSearch: () => { this.selectTab(0); } })
      }
      .hideTitleBar(true).backgroundColor(MovieTheme.background)
        .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
    } else if (name === 'detail') {
      DetailPage({ movie: param as MovieSummary, backTitle: '浏览记录', scope: 'history', wide: this.isWide,
        onBack: () => { this.closeMovie(this.historyPaths); } })
    }
  }

  build() {
    Row() {
      // Kept mounted at width 0 on compact screens so the Tabs state survives crossing the breakpoint.
      Column() {
        if (this.isWide) {
          this.desktopSidebar()
        }
      }
      .width(this.isWide ? DESKTOP_SIDEBAR_WIDTH : 0)
      .height('100%')
      .backgroundColor(MovieTheme.surface)
      .border({ width: { right: this.isWide ? 0.5 : 0 }, color: MovieTheme.separator })
      .clip(true)

      Tabs({ barPosition: BarPosition.End, controller: this.tabs }) {
        TabContent() {
          Column() {
            Navigation(this.searchPaths) {
            }
            .navDestination(this.searchDestination)
            .mode(NavigationMode.Stack).hideTitleBar(true).hideToolBar(true)
            .backgroundColor(MovieTheme.background).width('100%').height('100%')
            .constraintSize({ maxWidth: this.isWide ? DESKTOP_CONTENT_MAX_WIDTH : '100%' })
          }
          .width('100%').height('100%').alignItems(HorizontalAlign.Center).backgroundColor(MovieTheme.background)
        }.tabBar(this.bottomTabItem(0, $r('app.media.ic_search'), '搜索'))
        TabContent() {
          Column() {
            Navigation(this.historyPaths) {
            }
            .navDestination(this.historyDestination)
            .mode(NavigationMode.Stack).hideTitleBar(true).hideToolBar(true)
            .backgroundColor(MovieTheme.background).width('100%').height('100%')
            .constraintSize({ maxWidth: this.isWide ? DESKTOP_CONTENT_MAX_WIDTH : '100%' })
          }
          .width('100%').height('100%').alignItems(HorizontalAlign.Center).backgroundColor(MovieTheme.background)
        }.tabBar(this.bottomTabItem(1, $r('app.media.ic_history'), '浏览记录'))
      }
      .barHeight(this.isWide ? 0 : 56)
      .barBackgroundColor(MovieTheme.background)
      .scrollable(false)
      .animationDuration(180)
      .layoutWeight(1)
      .height('100%')
      .backgroundColor(MovieTheme.background)
      .onChange((index: number) => {
        this.currentIndex = index;
        if (index === 1) {
          this.historyVm.refresh();
        }
      })
    }
    .width('100%').height('100%').backgroundColor(MovieTheme.background)
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
    .onAreaChange((_oldValue: Area, newValue: Area) => {
      this.applyWidth(newValue);
    })
  }
}
