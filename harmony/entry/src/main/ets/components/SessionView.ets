import { BreathStep } from '../common/BreathRhythm';
import { BreathSession } from '../common/BreathSession';
import { BreathCanvas } from './BreathCanvas';

/** 全屏的呼吸页。做完显示「好了」后自己收起；中途结束或返回不显示「好了」。 */
@ComponentV2
export struct SessionView {
  @Param @Require session: BreathSession;

  build() {
    Column() {
      Blank()
      Stack() {
        if (this.session.running) {
          BreathCanvas({
            skin: this.session.skin,
            started: this.session.phaseBegan,
            duration: this.session.phaseDuration,
            inhaling: this.session.step === BreathStep.INHALE,
            word: this.session.step === BreathStep.INHALE ? this.session.s('吸气', 'Inhale') : this.session.s('呼气', 'Exhale'),
            side: 340
          })
        } else {
          Column({ space: 10 }) {
            Text(this.session.step === BreathStep.DONE ? this.session.s('好了', 'Done') : this.session.s('一口', 'Yikou'))
              .fontSize(34)
              .fontWeight(FontWeight.Medium)
              .fontColor($r('sys.color.ohos_id_color_text_primary'))
            Text(this.session.step === BreathStep.DONE
              ? this.session.s('这一分钟到了。', 'That minute is done.')
              : this.session.s('跟着呼吸一分钟。', 'Breathe for one minute.'))
              .fontColor($r('sys.color.ohos_id_color_text_secondary'))
          }
        }
      }
      .width(340)
      .height(340)
      Blank()
      Button(this.session.s('结束', 'End'))
        .type(ButtonType.Capsule)
        .backgroundColor(Color.Transparent)
        .border({ width: 1, color: this.session.skin.glow.css(1) })
        .fontColor(this.session.skin.glow.css(1))
        .opacity(this.session.running ? 1 : 0)
        .enabled(this.session.running)
        .onClick(() => this.session.stop())
        .margin({ bottom: 40 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('sys.color.ohos_id_color_background'))
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
  }
}
