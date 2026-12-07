/** 设置页里的单选胶囊。 */
@ComponentV2
export struct Chip {
  @Param title: string = '';
  @Param selected: boolean = false;
  @Param accent: string = '';
  @Event onTap: () => void = () => {};

  build() {
    Button(this.title)
      .type(ButtonType.Capsule)
      .fontSize(14)
      .height(34)
      .fontColor(this.selected ? Color.White : $r('sys.color.ohos_id_color_text_primary'))
      .backgroundColor(this.selected ? this.accent : $r('sys.color.ohos_id_color_button_normal'))
      .onClick(() => this.onTap())
  }
}

/** 设置页里的开关行。 */
@ComponentV2
export struct SwitchRow {
  @Param title: string = '';
  @Param isOn: boolean = false;
  @Param accent: string = '';
  @Event onChange: (value: boolean) => void = (value: boolean) => {};

  build() {
    Row() {
      Text(this.title).fontSize(16).fontColor($r('sys.color.ohos_id_color_text_primary')).layoutWeight(1)
      Toggle({ type: ToggleType.Switch, isOn: this.isOn })
        .selectedColor(this.accent)
        .onChange((value: boolean) => this.onChange(value))
    }
    .width('100%')
    .padding({ top: 6, bottom: 6 })
  }
}
