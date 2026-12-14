import { MovieTheme } from '../common/MovieTheme';

@ComponentV2
export struct StatePanel {
  @Param title: string = '';
  @Param message: string = '';
  @Param loading: boolean = false;
  @Param actionText: string = '';
  @Event onAction: () => void = () => {};

  build() {
    Column({ space: 12 }) {
      if (this.loading) {
        LoadingProgress().width(34).height(34).color(MovieTheme.accent).margin({ bottom: 8 })
      } else {
        Image($r('app.media.ic_search')).fillColor(MovieTheme.tertiary)
          .width(66).height(66).padding(18).backgroundColor(MovieTheme.elevated)
          .borderRadius(20).margin({ bottom: 6 })
      }
      Text(this.title).fontSize(18).fontWeight(FontWeight.Medium)
        .fontColor(MovieTheme.text).textAlign(TextAlign.Center)
      Text(this.message).fontSize(14).lineHeight(22).fontColor(MovieTheme.secondary)
        .textAlign(TextAlign.Center).constraintSize({ maxWidth: 280 })
      if (this.actionText.length > 0) {
        Button(this.actionText).fontSize(15).fontWeight(FontWeight.Medium)
          .fontColor(MovieTheme.onAccent).backgroundColor(MovieTheme.accent)
          .height(44).padding({ left: 28, right: 28 }).margin({ top: 8 })
          .onClick(() => this.onAction())
      }
    }.width('100%').height('100%').justifyContent(FlexAlign.Center).padding(24)
  }
}
