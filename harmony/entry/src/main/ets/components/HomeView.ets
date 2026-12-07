import { BreathSession } from '../common/BreathSession';
import { BreathCanvas } from './BreathCanvas';

@ComponentV2
export struct HomeView {
  @Param @Require session: BreathSession;
  @Event onSettings: () => void = () => {};

  build() {
    Stack({ alignContent: Alignment.TopEnd }) {
      Column() {
        Blank()
        BreathCanvas({ skin: this.session.skin, side: 180, selfBreathing: true })
        Text(this.session.s('一口', 'Yikou'))
          .fontSize(34)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('sys.color.ohos_id_color_text_primary'))
          .margin({ top: 28 })
        Text(this.session.s('跟着呼吸一分钟。', 'Breathe for one minute.'))
          .fontSize(16)
          .fontColor($r('sys.color.ohos_id_color_text_secondary'))
          .margin({ top: 8 })
        Blank()
        Button(this.session.s('开始', 'Start'))
          .type(ButtonType.Capsule)
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .backgroundColor(this.session.skin.glow.css(1))
          .width('70%')
          .constraintSize({ maxWidth: 260 })
          .height(52)
          .onClick(() => this.session.begin())
        Text(this.session.s('吸 4 秒，呼 6 秒，六次。', 'Inhale 4 s, exhale 6 s, six times.'))
          .fontSize(12)
          .fontColor($r('sys.color.ohos_id_color_text_tertiary'))
          .margin({ top: 14, bottom: 32 })
      }
      .width('100%')
      .height('100%')
      .padding({ left: 24, right: 24 })

      Button(this.session.s('设置', 'Settings'))
        .type(ButtonType.Normal)
        .backgroundColor(Color.Transparent)
        .fontColor(this.session.skin.glow.css(1))
        .margin(8)
        .onClick(() => this.onSettings())
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.session.skin.glow.css(0.06))
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
  }
}
