@Entry
@Component
struct WidgetCard {
  build() {
    Stack({ alignContent: Alignment.BottomStart }) {
      Image($r('app.media.widget_still'))
        .width('100%')
        .height('100%')
        .objectFit(ImageFit.Cover)
      Column({ space: 2 }) {
        Text($r('app.string.app_name'))
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor(Color.White)
        Text($r('app.string.widget_tap'))
          .fontSize(12)
          .fontColor('rgba(255,255,255,0.7)')
      }
      .alignItems(HorizontalAlign.Start)
      .padding(14)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Color.Black)
    .onClick(() => {
      postCardAction(this, {
        action: 'router',
        abilityName: 'EntryAbility',
        params: { yikouStart: '1' }
      });
    })
  }
}
