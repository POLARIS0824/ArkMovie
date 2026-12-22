import BuildProfile from 'BuildProfile';
import { MovieTheme } from '../common/MovieTheme';
import { WindowInsets } from '../common/WindowInsets';
import { RESULT_COLUMNS } from '../common/Layout';
import { MovieCard } from '../components/MovieCard';
import { StatePanel } from '../components/StatePanel';
import { OmdbClient } from '../data/OmdbClient';
import { MovieSummary } from '../model/MovieModels';
import {
  PageFailed,
  PageIdle,
  PageLoading,
  SearchEmpty,
  SearchFailed,
  SearchIdle,
  SearchLoading,
  SearchReady
} from '../model/SearchState';
import { SearchViewModel } from '../viewmodel/SearchViewModel';

@ComponentV2
export struct SearchPage {
  @Param vm: SearchViewModel = new SearchViewModel(new OmdbClient(BuildProfile.OMDB_API_KEY));
  @Event onMovieClick: (movie: MovieSummary) => void = (_: MovieSummary) => {};
  @Param wide: boolean = false;
  @Local private topInset: number = 0;
  @Local private hoveredKeyword: string = '';
  private scroller: Scroller = new Scroller();

  aboutToAppear(): void {
    this.topInset = this.getUIContext().px2vp(WindowInsets.topPx);
  }

  private chunkMovies(movies: MovieSummary[]): MovieSummary[][] {
    const rows: MovieSummary[][] = [];
    for (let i = 0; i < movies.length; i += RESULT_COLUMNS) {
      rows.push(movies.slice(i, i + RESULT_COLUMNS));
    }
    return rows;
  }

  private submit(keyword: string): void {
    this.getUIContext().getFocusController().clearFocus();
    this.vm.search(keyword);
    this.scroller.scrollEdge(Edge.Top);
  }

  // Sticky group header: the only part that stays pinned while the list scrolls.
  @Builder
  searchBar() {
    Column() {
      Search({ value: this.vm.input, placeholder: '电影名称，试试 Batman' })
        .searchButton('搜索', { autoDisable: false, fontColor: MovieTheme.accent, fontSize: 15 })
        .searchIcon({ color: MovieTheme.secondary, size: 18 })
        .fontColor(MovieTheme.text).placeholderColor(MovieTheme.secondary).textFont({ size: 16 })
        .backgroundColor(MovieTheme.elevated).height(44).borderRadius(12)
        .onChange((value: string) => { this.vm.input = value; })
        .onSubmit(() => this.submit(this.vm.input)).id('movie-search')
    }
    .width('100%')
    .padding({ left: 20, right: 20, top: this.topInset + 12, bottom: 12 })
    .backgroundColor(MovieTheme.background)
  }

  @Builder
  suggestedMovie(keyword: string, caption: string, last: boolean) {
    Column() {
      Row({ space: 13 }) {
        Image($r('app.media.ic_film')).fillColor(MovieTheme.accent).width(42).height(42).padding(10)
          .backgroundColor(MovieTheme.accentSoft).borderRadius(11)
        Column({ space: 5 }) {
          Text(keyword).fontSize(16).fontWeight(FontWeight.Medium).fontColor(MovieTheme.text)
          Text(caption).fontSize(12).fontColor(MovieTheme.secondary)
        }.alignItems(HorizontalAlign.Start).layoutWeight(1)
        Image($r('app.media.ic_chevron')).fillColor(MovieTheme.tertiary).width(16).height(16)
      }.width('100%').padding({ left: 16, right: 14, top: 15, bottom: 15 })
        .backgroundColor(this.hoveredKeyword === keyword ? MovieTheme.elevated : Color.Transparent)
        .onHover((isHover: boolean) => {
          if (isHover) {
            this.hoveredKeyword = keyword;
          } else if (this.hoveredKeyword === keyword) {
            this.hoveredKeyword = '';
          }
        })
      if (!last) {
        Divider().strokeWidth(0.5).color(MovieTheme.separator).margin({ left: 71 })
      }
    }.width('100%').onClick(() => this.submit(keyword)).id('suggestion-' + keyword)
  }

  @Builder
  suggestions() {
    Column({ space: 14 }) {
      Text('从这些片名开始').fontSize(20).fontWeight(FontWeight.Bold)
        .fontColor(MovieTheme.text).width('100%')
      Column() {
        this.suggestedMovie('Batman', '重返哥谭，寻找黑暗中的光', false)
        this.suggestedMovie('Interstellar', '穿越星海，探索时间与爱', false)
        this.suggestedMovie('Spider-Man', '平凡生活里的英雄故事', true)
      }.width('100%').backgroundColor(MovieTheme.surface).borderRadius(16).clip(true)
      Text('支持英文片名。点击上方片名，开始探索。')
        .fontSize(12).lineHeight(19).fontColor(MovieTheme.secondary).width('100%').padding({ left: 3, right: 3 })
    }
    .width('100%')
    .padding({ left: 20, right: 20, top: 8 })
  }

  @Builder
  quickSearch() {
    Row({ space: 8 }) {
      ForEach(['Batman', 'Interstellar', 'Spider-Man'], (keyword: string) => {
        Button(keyword, { type: ButtonType.Normal }).fontSize(12).fontColor(MovieTheme.accent)
          .backgroundColor(MovieTheme.surface).borderRadius(9).height(30)
          .padding({ left: 11, right: 11 }).onClick(() => this.submit(keyword))
      }, (keyword: string) => keyword)
    }
    .width('100%')
    .padding({ left: 20, right: 20, top: 4, bottom: 14 })
  }

  @Builder
  resultsHeader() {
    Row() {
      Text('搜索结果').fontSize(19).fontWeight(FontWeight.Bold).fontColor(MovieTheme.text)
      Blank()
      Text(this.vm.loadedSummary).fontSize(11).fontColor(MovieTheme.secondary)
    }
    .width('100%')
    .padding({ left: 20, right: 20, bottom: 12 })
  }

  @Builder
  footer() {
    Column({ space: 9 }) {
      if (this.vm.pageState instanceof PageLoading) {
        Row({ space: 8 }) {
          LoadingProgress().width(20).height(20).color(MovieTheme.accent)
          Text('正在加载').fontSize(12).fontColor(MovieTheme.secondary)
        }
      } else if (this.vm.pageState instanceof PageFailed) {
        Text(this.vm.pageState.message).fontSize(12).fontColor(MovieTheme.danger).textAlign(TextAlign.Center)
        Button('重试下一页').fontSize(14).fontColor(MovieTheme.accent)
          .backgroundColor(MovieTheme.surface).height(40)
          .onClick(() => { this.vm.loadMore(); }).id('retry-next-page')
      } else if (this.vm.pageState instanceof PageIdle) {
        Button('加载更多').fontSize(14).fontColor(MovieTheme.accent)
          .backgroundColor(MovieTheme.surface).height(40)
          .onClick(() => { this.vm.loadMore(); }).id('load-more')
      } else {
        Text(this.vm.pageDoneHint)
          .fontSize(12).fontColor(MovieTheme.secondary).textAlign(TextAlign.Center)
      }
    }
    .width('100%')
    .padding({ left: 20, right: 20, top: 18, bottom: 24 })
  }

  build() {
    List({ space: 0, scroller: this.scroller }) {
      ListItemGroup({ header: this.searchBar() }) {
        if (this.vm.state instanceof SearchIdle) {
          ListItem() {
            this.suggestions()
          }
        } else {
          ListItem() {
            this.quickSearch()
          }
          if (this.vm.state instanceof SearchLoading) {
            ListItem() {
              Column() {
                StatePanel({ title: '正在搜索电影', message: '稍等片刻，精彩即将呈现', loading: true })
              }.width('100%').height(420)
            }
          } else if (this.vm.state instanceof SearchFailed) {
            ListItem() {
              Column() {
                StatePanel({ title: '暂时无法搜索', message: this.vm.state.message, actionText: '重试',
                  onAction: () => this.submit(this.vm.keyword) })
              }.width('100%').height(420)
            }
          } else if (this.vm.state instanceof SearchEmpty) {
            ListItem() {
              Column() {
                StatePanel({ title: '没有找到相关电影', message: '试试英文片名，或换一个更简短的关键词。' })
              }.width('100%').height(420)
            }
          } else if (this.vm.state instanceof SearchReady) {
            ListItem() {
              this.resultsHeader()
            }
            if (this.wide) {
              Repeat<MovieSummary[]>(this.chunkMovies(this.vm.resultMovies))
                .each((row: RepeatItem<MovieSummary[]>) => {
                  ListItem() {
                    Row({ space: 12 }) {
                      ForEach(row.item, (movie: MovieSummary) => {
                        Column() {
                          MovieCard({ movie: movie, scope: 'search', standalone: true, onOpen: this.onMovieClick })
                        }.layoutWeight(1)
                      }, (movie: MovieSummary) => movie.imdbID)
                      if (row.item.length < RESULT_COLUMNS) {
                        Blank().layoutWeight(1)
                      }
                    }
                    .width('100%')
                    .padding({ left: 20, right: 20, bottom: 12 })
                    .alignItems(VerticalAlign.Top)
                  }
                })
                .key((row: MovieSummary[]) => row.map((movie: MovieSummary) => movie.imdbID).join('|'))
                .virtualScroll()
            } else {
              Repeat<MovieSummary>(this.vm.resultMovies)
                .each((item: RepeatItem<MovieSummary>) => {
                  ListItem() {
                    MovieCard({ movie: item.item, scope: 'search', first: item.index === 0,
                      last: item.index === this.vm.resultMovies.length - 1, onOpen: this.onMovieClick })
                  }.padding({ left: 20, right: 20 })
                })
                .key((movie: MovieSummary) => movie.imdbID)
                .virtualScroll()
            }
            ListItem() {
              this.footer()
            }
          }
        }
      }
    }
    .width('100%').height('100%')
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP])
    .backgroundColor(MovieTheme.background)
    .scrollBar(this.wide ? BarState.Auto : BarState.Off)
    .sticky(StickyStyle.Header)
    .onReachEnd(() => {
      if (this.vm.pageState instanceof PageIdle) {
        this.vm.loadMore();
      }
    })
    .id('search-results')
  }
}
