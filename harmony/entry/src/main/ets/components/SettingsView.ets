import { BreathSession } from '../common/BreathSession';
import { BreathSkin } from '../common/BreathSkin';
import { LanguageChoice, ThemeChoice } from '../common/Prefs';
import { Chip, SwitchRow } from './Chip';

@ComponentV2
export struct SettingsView {
  @Param @Require session: BreathSession;
  @Event onAbout: () => void = () => {};
  @Event onBack: () => void = () => {};

  @Builder
  label(text: string) {
    Text(text)
      .fontSize(14)
      .fontColor($r('sys.color.ohos_id_color_text_secondary'))
      .margin({ top: 18, bottom: 8 })
  }

  build() {
    Scroll() {
      Column() {
        Row() {
          Text(this.session.s('设置', 'Settings'))
            .fontSize(22)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('sys.color.ohos_id_color_text_primary'))
            .layoutWeight(1)
          Button(this.session.s('完成', 'Done'))
            .backgroundColor(Color.Transparent)
            .fontColor(this.session.skin.glow.css(1))
            .onClick(() => this.onBack())
        }
        .width('100%')
        .padding({ top: 8, bottom: 8 })

        this.label(this.session.s('语言', 'Language'))
        Row({ space: 8 }) {
          Chip({
            title: this.session.s('跟随系统', 'System'),
            selected: this.session.language === LanguageChoice.SYSTEM,
            accent: this.session.skin.glow.css(1),
            onTap: () => this.session.setLanguage(LanguageChoice.SYSTEM)
          })
          Chip({
            title: '中文',
            selected: this.session.language === LanguageChoice.ZH,
            accent: this.session.skin.glow.css(1),
            onTap: () => this.session.setLanguage(LanguageChoice.ZH)
          })
          Chip({
            title: 'English',
            selected: this.session.language === LanguageChoice.EN,
            accent: this.session.skin.glow.css(1),
            onTap: () => this.session.setLanguage(LanguageChoice.EN)
          })
        }

        this.label(this.session.s('主题', 'Theme'))
        Row({ space: 8 }) {
          Chip({
            title: this.session.s('跟随系统', 'System'),
            selected: this.session.theme === ThemeChoice.SYSTEM,
            accent: this.session.skin.glow.css(1),
            onTap: () => this.session.setTheme(ThemeChoice.SYSTEM)
          })
          Chip({
            title: this.session.s('亮色', 'Light'),
            selected: this.session.theme === ThemeChoice.LIGHT,
            accent: this.session.skin.glow.css(1),
            onTap: () => this.session.setTheme(ThemeChoice.LIGHT)
          })
          Chip({
            title: this.session.s('暗色', 'Dark'),
            selected: this.session.theme === ThemeChoice.DARK,
            accent: this.session.skin.glow.css(1),
            onTap: () => this.session.setTheme(ThemeChoice.DARK)
          })
        }

        this.label(this.session.s('皮肤', 'Skin'))
        Row({ space: 12 }) {
          ForEach(BreathSkin.ALL, (skin: BreathSkin) => {
            Circle()
              .width(34)
              .height(34)
              .fill(skin.glow.css(1))
              .border({
                width: 2,
                radius: 17,
                color: this.session.skin === skin ? $r('sys.color.ohos_id_color_text_primary') : Color.Transparent
              })
              .accessibilityText(skin.label(this.session.chinese))
              .onClick(() => this.session.setSkin(skin))
          }, (skin: BreathSkin) => skin.key)
        }

        Column() {
          SwitchRow({
            title: this.session.s('提示音', 'Sound'),
            isOn: this.session.soundOn,
            accent: this.session.skin.glow.css(1),
            onChange: (value: boolean) => this.session.setSound(value)
          })
          SwitchRow({
            title: this.session.s('触感', 'Haptics'),
            isOn: this.session.hapticsOn,
            accent: this.session.skin.glow.css(1),
            onChange: (value: boolean) => this.session.setHaptics(value)
          })
        }
        .margin({ top: 12 })

        Text(this.session.s('吸气和呼气交换时，有一声很轻的提示或一下轻振。', 'A quiet tone or a light tap marks each turn between inhale and exhale.'))
          .fontSize(12)
          .fontColor($r('sys.color.ohos_id_color_text_tertiary'))
          .width('100%')
          .margin({ top: 4, bottom: 16 })

        Button(this.session.s('关于', 'About'))
          .backgroundColor(Color.Transparent)
          .fontColor(this.session.skin.glow.css(1))
          .padding(0)
          .onClick(() => this.onAbout())

        Text(this.session.s('也可以长按图标选「开始一口」，或在桌面放上一口的服务卡片。', 'Long-press the icon for Start Yikou, or add the Yikou card to your home screen.'))
          .fontSize(12)
          .fontColor($r('sys.color.ohos_id_color_text_tertiary'))
          .width('100%')
          .margin({ top: 8, bottom: 24 })
      }
      .alignItems(HorizontalAlign.Start)
      .padding({ left: 20, right: 20 })
    }
    .width('100%')
    .height('100%')
    .align(Alignment.Top)
    .backgroundColor($r('sys.color.ohos_id_color_background'))
  }
}
