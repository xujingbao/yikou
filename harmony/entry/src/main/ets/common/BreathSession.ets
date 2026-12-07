import { common, ConfigurationConstant } from '@kit.AbilityKit';
import { audio } from '@kit.AudioKit';
import { media } from '@kit.MediaKit';
import { vibrator } from '@kit.SensorServiceKit';
import { window } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { BreathRhythm, BreathStep, nowSeconds } from './BreathRhythm';
import { BreathSkin } from './BreathSkin';
import { LanguageChoice, Prefs, ThemeChoice } from './Prefs';

const DOMAIN = 0x5900;
const TAG = 'Yikou';

function sleep(seconds: number): Promise<void> {
  return new Promise<void>((resolve: () => void) => {
    setTimeout(resolve, seconds * 1000);
  });
}

/** 一口的状态。只有一份，页面、能力和卡片入口都走这里。 */
@ObservedV2
export class BreathSession {
  static readonly shared: BreathSession = new BreathSession();

  @Trace language: LanguageChoice = LanguageChoice.SYSTEM;
  @Trace theme: ThemeChoice = ThemeChoice.SYSTEM;
  @Trace skin: BreathSkin = BreathSkin.TEAL;
  @Trace soundOn: boolean = false;
  @Trace hapticsOn: boolean = true;

  @Trace step: BreathStep = BreathStep.IDLE;
  @Trace phaseBegan: number = nowSeconds();
  @Trace phaseDuration: number = BreathRhythm.INHALE_SECONDS;
  /** 呼吸页是否盖在最上面。做完或中途结束后收起。 */
  @Trace presented: boolean = false;

  private context?: common.UIAbilityContext;
  private prefs?: Prefs;
  private run: number = 0;
  private pool?: media.SoundPool;
  private inhaleSound: number = -1;
  private exhaleSound: number = -1;

  get running(): boolean {
    return this.step === BreathStep.INHALE || this.step === BreathStep.EXHALE;
  }

  get chinese(): boolean {
    return Prefs.chinese(this.language);
  }

  s(zh: string, en: string): string {
    return this.chinese ? zh : en;
  }

  attach(context: common.UIAbilityContext): void {
    this.context = context;
    const prefs = new Prefs(context);
    this.prefs = prefs;
    this.language = prefs.language;
    this.theme = prefs.theme;
    this.skin = BreathSkin.from(prefs.skin);
    this.soundOn = prefs.soundOn;
    this.hapticsOn = prefs.hapticsOn;
    this.applyTheme();
  }

  setLanguage(value: LanguageChoice): void {
    this.language = value;
    if (this.prefs) {
      this.prefs.language = value;
    }
  }

  setTheme(value: ThemeChoice): void {
    this.theme = value;
    if (this.prefs) {
      this.prefs.theme = value;
    }
    this.applyTheme();
  }

  setSkin(value: BreathSkin): void {
    this.skin = value;
    if (this.prefs) {
      this.prefs.skin = value.key;
    }
  }

  setSound(value: boolean): void {
    this.soundOn = value;
    if (this.prefs) {
      this.prefs.soundOn = value;
    }
  }

  setHaptics(value: boolean): void {
    this.hapticsOn = value;
    if (this.prefs) {
      this.prefs.hapticsOn = value;
    }
  }

  /** 立刻开始。正在吸气或呼气时不重来。 */
  begin(): void {
    this.presented = true;
    if (this.running) {
      return;
    }
    this.run += 1;
    this.loop(this.run);
  }

  /** 中途结束，不出现「好了」。 */
  stop(): void {
    this.run += 1;
    this.step = BreathStep.IDLE;
    this.presented = false;
    this.keepScreenOn(false);
  }

  private async loop(token: number): Promise<void> {
    this.keepScreenOn(true);
    for (let i = 0; i < BreathRhythm.CYCLES; i++) {
      this.enter(BreathStep.INHALE, BreathRhythm.INHALE_SECONDS);
      await sleep(BreathRhythm.INHALE_SECONDS);
      if (token !== this.run) {
        return;
      }
      this.enter(BreathStep.EXHALE, BreathRhythm.EXHALE_SECONDS);
      await sleep(BreathRhythm.EXHALE_SECONDS);
      if (token !== this.run) {
        return;
      }
    }
    this.step = BreathStep.DONE;
    this.keepScreenOn(false);
    await sleep(BreathRhythm.DONE_SECONDS);
    if (token !== this.run) {
      return;
    }
    this.step = BreathStep.IDLE;
    this.presented = false;
  }

  private enter(next: BreathStep, seconds: number): void {
    this.phaseBegan = nowSeconds();
    this.phaseDuration = seconds;
    this.step = next;
    this.cue(next === BreathStep.INHALE);
  }

  private cue(inhaling: boolean): void {
    if (this.soundOn) {
      this.playTone(inhaling);
    }
    if (this.hapticsOn) {
      const effect: vibrator.VibrateTime = { type: 'time', duration: inhaling ? 18 : 12 };
      const attribute: vibrator.VibrateAttribute = { usage: 'touch' };
      vibrator.startVibration(effect, attribute)
        .catch((error: Error) => hilog.warn(DOMAIN, TAG, 'vibration failed: %{public}s', error.message));
    }
  }

  private async playTone(inhaling: boolean): Promise<void> {
    try {
      const pool = await this.soundPool();
      const id = inhaling ? this.inhaleSound : this.exhaleSound;
      if (id >= 0) {
        const params: media.PlayParameters = { leftVolume: 0.4, rightVolume: 0.4 };
        await pool.play(id, params);
      }
    } catch (error) {
      hilog.warn(DOMAIN, TAG, 'tone failed: %{public}s', (error as Error).message);
    }
  }

  private async soundPool(): Promise<media.SoundPool> {
    if (this.pool) {
      return this.pool;
    }
    const info: audio.AudioRendererInfo = {
      usage: audio.StreamUsage.STREAM_USAGE_NOTIFICATION,
      rendererFlags: 0
    };
    const pool = await media.createSoundPool(2, info);
    this.pool = pool;
    if (this.context) {
      const manager = this.context.resourceManager;
      const inhale = manager.getRawFdSync('inhale.wav');
      const exhale = manager.getRawFdSync('exhale.wav');
      this.inhaleSound = await pool.load(inhale.fd, inhale.offset, inhale.length);
      this.exhaleSound = await pool.load(exhale.fd, exhale.offset, exhale.length);
    }
    return pool;
  }

  private keepScreenOn(on: boolean): void {
    if (!this.context) {
      return;
    }
    window.getLastWindow(this.context)
      .then((win: window.Window) => win.setWindowKeepScreenOn(on))
      .catch((error: Error) => hilog.warn(DOMAIN, TAG, 'keep screen on failed: %{public}s', error.message));
  }

  private applyTheme(): void {
    if (!this.context) {
      return;
    }
    const mode = this.theme === ThemeChoice.LIGHT ? ConfigurationConstant.ColorMode.COLOR_MODE_LIGHT
      : this.theme === ThemeChoice.DARK ? ConfigurationConstant.ColorMode.COLOR_MODE_DARK
        : ConfigurationConstant.ColorMode.COLOR_MODE_NOT_SET;
    this.context.getApplicationContext().setColorMode(mode);
  }
}
