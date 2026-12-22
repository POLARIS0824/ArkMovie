import { MovieTheme } from '../common/MovieTheme';
import { MovieSummary } from '../model/MovieModels';

@ComponentV2
export struct MovieCard {
  @Param movie: MovieSummary = new MovieSummary();
  @Param caption: string = '';
  @Param first: boolean = false;
  @Param last: boolean = false;
  @Param scope: string = 'search';
  @Param standalone: boolean = false;
  @Local hovered: boolean = false;
  @Event onOpen: (movie: MovieSummary) => void = (_: MovieSummary) => {};

  build() {
    Column() {
      Row({ space: 14 }) {
        Image(this.movie.poster || $r('app.media.poster_placeholder'))
          .alt($r('app.media.poster_placeholder'))
          .width(54).height(80).objectFit(ImageFit.Cover).borderRadius(7)
          .backgroundColor(MovieTheme.elevated)
          .geometryTransition('poster-' + this.scope + '-' + this.movie.imdbID)
          .accessibilityText(this.movie.title + ' 海报')
        Column({ space: 5 }) {
          Text(this.movie.title)
            .fontSize(16).fontWeight(FontWeight.Medium).fontColor(MovieTheme.text)
            .maxLines(2).textOverflow({ overflow: TextOverflow.Ellipsis }).width('100%')
          Text((this.movie.year || '年份未知') + ' · 电影').fontSize(13).fontColor(MovieTheme.secondary)
          if (this.caption) {
            Text(this.caption).fontSize(11).fontColor(MovieTheme.secondary)
              .maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
          }
        }.alignItems(HorizontalAlign.Start).layoutWeight(1)
        Image($r('app.media.ic_chevron')).fillColor(MovieTheme.tertiary).width(16).height(16)
      }.width('100%').padding({ left: 14, right: 12, top: 12, bottom: 12 })
      if (!this.last) {
        Divider().color(MovieTheme.separator).strokeWidth(0.5).margin({ left: 82 })
      }
    }
    .width('100%')
    .backgroundColor(this.hovered ? MovieTheme.elevated : MovieTheme.surface)
    .borderRadius(this.standalone ? 14 : { topLeft: this.first ? 16 : 0, topRight: this.first ? 16 : 0,
      bottomLeft: this.last ? 16 : 0, bottomRight: this.last ? 16 : 0 })
    .clip(true)
    .onHover((isHover: boolean) => { this.hovered = isHover; })
    .onClick(() => this.onOpen(this.movie))
    .id('movie-' + this.movie.imdbID)
    .accessibilityText(this.movie.title + '，' + this.movie.year + '，' + (this.caption || '查看详情'))
  }
}
