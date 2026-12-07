import { bundleManager, common } from '@kit.AbilityKit';
import { BreathSession } from '../common/BreathSession';
import { meaningParagraphs } from '../common/Meaning';
import { BreathCanvas } from './BreathCanvas';
import { RisingLines } from './RisingLines';

@ComponentV2
export struct AboutView {
  @Param @Require session: BreathSession;
  @Event onBack: () => void = () => {};

  private readonly version: string =
    bundleManager.getBundleInfoForSelfSync(bundleManager.BundleFlag.GET_BUNDLE_INFO_DEFAULT).versionName;

  build() {
    Column() {
      Button(this.session.s('返回', 'Back'))
        .backgroundColor(Color.Transparent)
        .fontColor(this.session.skin.glow.css(1))
        .alignSelf(ItemAlign.Start)
        .onClick(() => this.onBack())
      BreathCanvas({ skin: this.session.skin, side: 120, selfBreathing: true })
        .margin({ top: 12 })
      Text(this.session.s('一口', 'Yikou'))
        .fontSize(22)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('sys.color.ohos_id_color_text_primary'))
        .margin({ top: 12 })
      Text(this.session.s(`版本 ${this.version}`, `Version ${this.version}`))
        .fontSize(14)
        .fontColor($r('sys.color.ohos_id_color_text_secondary'))
        .margin({ top: 4 })
      Text(this.session.s('跟着呼吸一分钟。', 'Breathe for one minute.'))
        .fontSize(14)
        .fontColor($r('sys.color.ohos_id_color_text_secondary'))
        .margin({ top: 8 })
      RisingLines({ paragraphs: meaningParagraphs(this.session.chinese) })
        .margin({ top: 24 })
      Blank()
      Text('uecstudio.com/yikou')
        .fontSize(12)
        .fontColor(this.session.skin.glow.css(1))
        .onClick(() => {
          const context = this.getUIContext().getHostContext() as common.UIAbilityContext;
          context.openLink('https://uecstudio.com/yikou/');
        })
      Text('© 2026 UEC Studio')
        .fontSize(12)
        .fontColor($r('sys.color.ohos_id_color_text_secondary'))
        .margin({ top: 6, bottom: 20 })
    }
    .width('100%')
    .height('100%')
    .padding({ left: 28, right: 28 })
    .backgroundColor($r('sys.color.ohos_id_color_background'))
  }
}
