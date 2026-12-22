import BuildProfile from 'BuildProfile';
import { MovieTheme } from '../common/MovieTheme';
import { WindowInsets } from '../common/WindowInsets';
import { StatePanel } from '../components/StatePanel';
import { OmdbClient } from '../data/OmdbClient';
import { MovieDetail, MovieRating, MovieSummary } from '../model/MovieModels';
import { DetailViewModel } from '../viewmodel/DetailViewModel';

@ComponentV2
export struct DetailPage {
  @Param movie: MovieSummary = new MovieSummary();
  @Param backTitle: string = '搜索';
  @Param scope: string = 'search';
  @Param wide: boolean = false;
  @Local vm: DetailViewModel = new DetailViewModel(new OmdbClient(BuildProfile.OMDB_API_KEY));
  @Local expandedPlot: boolean = false;
  @Local private topInset: number = 0;
  @Event onBack: () => void = () => {};

  aboutToAppear(): void {
    this.topInset = this.getUIContext().px2vp(WindowInsets.topPx);
    this.vm.load(this.movie.imdbID);
  }

  aboutToDisappear(): void {
    this.vm.dispose();
  }

  @Builder
  information(label: string, value: string, last: boolean = false) {
    Column() {
      Row({ space: 16 }) {
        Text(label).fontSize(14).fontColor(MovieTheme.secondary).width(43)
        Text(value || '暂无资料').fontSize(14).lineHeight(22).fontColor(MovieTheme.text)
          .layoutWeight(1).textAlign(TextAlign.Start)
      }.width('100%').alignItems(VerticalAlign.Top).padding({ left: 16, right: 16, top: 13, bottom: 13 })
      if (!last) {
        Divider().strokeWidth(0.5).color(MovieTheme.separator).margin({ left: 75 })
      }
    }.width('100%')
  }

  // 海报先由列表摘要渲染，详情返回后再补全，这样进入和返回都能做共享元素转场。
  @Builder
  hero() {
    Column({ space: 12 }) {
      Image(this.vm.detail?.movie.poster || this.movie.poster || $r('app.media.poster_placeholder'))
        .alt($r('app.media.poster_placeholder'))
        .width(this.wide ? 168 : 144).height(this.wide ? 248 : 212).objectFit(ImageFit.Cover).borderRadius(12)
        .backgroundColor(MovieTheme.elevated)
        .shadow({ radius: 16, color: '#25000000', offsetX: 0, offsetY: 7 })
        .geometryTransition('poster-' + this.scope + '-' + this.movie.imdbID)
        .margin({ bottom: 9 })
      Text(this.vm.detail?.movie.title || this.movie.title).fontSize(26).lineHeight(32).fontWeight(FontWeight.Bold)
        .fontColor(MovieTheme.text).textAlign(TextAlign.Center).width('100%')
      Text(this.vm.detail ? this.vm.detail.movie.year + (this.vm.detail.genre ? ' · ' + this.vm.detail.genre : '') :
        this.movie.year)
        .fontSize(13).lineHeight(21).fontColor(MovieTheme.secondary).textAlign(TextAlign.Center).width('100%')
      Row() {
        Column({ space: 6 }) {
          Text('IMDb 评分').fontSize(11).fontWeight(FontWeight.Medium).fontColor(MovieTheme.secondary)
          Row({ space: 4 }) {
            Image($r('app.media.ic_star')).width(17).height(17)
            Text(this.vm.detail?.imdbRating || '—').fontSize(20).fontWeight(FontWeight.Bold).fontColor(MovieTheme.text)
          }
        }.layoutWeight(1)
        Divider().vertical(true).height(32).color(MovieTheme.separator).strokeWidth(0.5)
        Column({ space: 7 }) {
          Text('片长').fontSize(11).fontWeight(FontWeight.Medium).fontColor(MovieTheme.secondary)
          Text(this.vm.detail?.runtime || '—').fontSize(17).fontWeight(FontWeight.Medium)
            .fontColor(MovieTheme.text).maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
        }.layoutWeight(1)
        Divider().vertical(true).height(32).color(MovieTheme.separator).strokeWidth(0.5)
        Column({ space: 7 }) {
          Text('分级').fontSize(11).fontWeight(FontWeight.Medium).fontColor(MovieTheme.secondary)
          Text(this.vm.detail?.rated || '—').fontSize(17).fontWeight(FontWeight.Medium)
            .fontColor(MovieTheme.text).maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
        }.layoutWeight(1)
      }.width('100%').height(76).backgroundColor(MovieTheme.surface).borderRadius(16)
        .margin({ top: 8 })
    }.width('100%').padding({ top: 14, left: 4, right: 4, bottom: 3 })
  }

  @Builder
  plotSection(detail: MovieDetail) {
    Column({ space: 12 }) {
      Text('故事梗概').fontSize(20).fontWeight(FontWeight.Bold).fontColor(MovieTheme.text).width('100%')
      Column({ space: 8 }) {
        Text(!this.expandedPlot && detail.plot.length > 240 ? detail.plot.slice(0, 240) + '…' :
          (detail.plot || '这部影片暂时没有剧情介绍。'))
          .fontSize(15).lineHeight(24).fontColor(MovieTheme.text).width('100%')
        if (detail.plot.length > 240) {
          Button(this.expandedPlot ? '收起' : '展开全部', { type: ButtonType.Normal })
            .fontSize(14).fontColor(MovieTheme.accent).backgroundColor(Color.Transparent)
            .height(32).padding({ left: 0, right: 12 }).alignSelf(ItemAlign.Start)
            .onClick(() => { this.expandedPlot = !this.expandedPlot; }).id('expand-plot')
        }
      }.width('100%').padding(16).backgroundColor(MovieTheme.surface).borderRadius(16)
    }.width('100%')
  }

  @Builder
  ratingSection(detail: MovieDetail) {
    Column({ space: 12 }) {
      Text('媒体评分').fontSize(20).fontWeight(FontWeight.Bold).fontColor(MovieTheme.text).width('100%')
      Column() {
        ForEach(detail.ratings, (rating: MovieRating, index: number) => {
          Column() {
            Row() {
              Text(rating.source).fontSize(14).fontColor(MovieTheme.text).layoutWeight(1)
              Text(rating.value).fontSize(16).fontWeight(FontWeight.Medium).fontColor(MovieTheme.secondary)
            }.width('100%').padding({ left: 16, right: 16, top: 16, bottom: 16 })
            if (index < detail.ratings.length - 1) {
              Divider().strokeWidth(0.5).color(MovieTheme.separator).margin({ left: 16 })
            }
          }
        }, (rating: MovieRating) => rating.source)
      }.width('100%').backgroundColor(MovieTheme.surface).borderRadius(16).clip(true)
    }.width('100%')
  }

  @Builder
  informationSection(detail: MovieDetail) {
    Column({ space: 12 }) {
      Text('影片资料').fontSize(20).fontWeight(FontWeight.Bold).fontColor(MovieTheme.text).width('100%')
      Column() {
        this.information('导演', detail.director)
        this.information('主演', detail.actors)
        this.information('编剧', detail.writer)
        this.information('上映', detail.released)
        this.information('地区', detail.country)
        this.information('语言', detail.language)
        this.information('奖项', detail.awards)
        this.information('票房', detail.boxOffice)
        this.information('IMDb', detail.movie.imdbID, true)
      }.width('100%').backgroundColor(MovieTheme.surface).borderRadius(16).clip(true)
    }.width('100%')
  }

  @Builder
  detailSections() {
    if (this.vm.loading) {
      Column() {
        StatePanel({ title: '正在加载详情', message: this.movie.title, loading: true })
      }.width('100%').height(260)
    } else if (this.vm.error) {
      Column() {
        StatePanel({ title: '暂时无法加载', message: this.vm.error, actionText: '重试',
          onAction: () => { this.vm.load(this.movie.imdbID); } })
      }.width('100%').height(260)
    } else if (this.vm.detail) {
      this.plotSection(this.vm.detail)
      if (this.vm.detail.ratings.length > 0) {
        this.ratingSection(this.vm.detail)
      }
      this.informationSection(this.vm.detail)
      Text('影片资料来自 OMDb').fontSize(11).fontColor(MovieTheme.secondary)
    }
  }

  build() {
    NavDestination() {
      Column() {
        Row() {
          Button({ type: ButtonType.Normal }) {
            Row({ space: 2 }) {
              Image($r('app.media.ic_back')).fillColor(MovieTheme.accent).width(23).height(23)
              Text(this.backTitle).fontSize(16).fontColor(MovieTheme.accent)
            }
          }.backgroundColor(Color.Transparent).height(44)
            .padding({ left: 0, right: 12 }).onClick(() => this.onBack()).id('detail-back')
            .accessibilityText('返回' + this.backTitle)
          Blank()
        }.width('100%').padding({ left: this.wide ? 24 : 12, right: 20, top: this.topInset + 4 })
          .backgroundColor(MovieTheme.background)
        Scroll() {
          if (this.wide) {
            Row({ space: 32 }) {
              Column() {
                this.hero()
              }.width(340).flexShrink(0)
              Column({ space: 25 }) {
                this.detailSections()
              }.layoutWeight(1).alignItems(HorizontalAlign.Start)
            }
            .width('100%')
            .alignItems(VerticalAlign.Top)
            .padding({ left: 24, right: 24, top: 8, bottom: 32 })
          } else {
            Column({ space: 25 }) {
              this.hero()
              this.detailSections()
            }.width('100%').padding({ left: 20, right: 20, bottom: 26 })
          }
        }.layoutWeight(1).width('100%').align(Alignment.TopStart)
          .scrollBar(this.wide ? BarState.Auto : BarState.Off)
      }.width('100%').height('100%').backgroundColor(MovieTheme.background)
        .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP])
    }.hideTitleBar(true).systemTransition(NavigationSystemTransitionType.NONE)
      .backgroundColor(MovieTheme.background)
  }
}
