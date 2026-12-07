import { AbilityConstant, UIAbility, Want } from '@kit.AbilityKit';
import { window } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { BreathSession } from '../common/BreathSession';

const DOMAIN = 0x5900;
const TAG = 'Yikou';

export default class EntryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    BreathSession.shared.attach(this.context);
    this.handle(want);
  }

  onNewWant(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    this.handle(want);
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    windowStage.loadContent('pages/Index', (error: BusinessError) => {
      if (error.code) {
        hilog.error(DOMAIN, TAG, 'load content failed: %{public}s', error.message);
      }
    });
  }

  /** 离开前台就停下，不出现「好了」。 */
  onBackground(): void {
    if (BreathSession.shared.presented) {
      BreathSession.shared.stop();
    }
  }

  /** 卡片和桌面快捷方式都带 yikouStart，直接开始。 */
  private handle(want: Want): void {
    const start = want.parameters?.['yikouStart'];
    if (start === '1') {
      BreathSession.shared.begin();
    }
  }
}
