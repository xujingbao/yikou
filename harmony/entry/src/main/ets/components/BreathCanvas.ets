import { displaySync } from '@kit.ArkGraphics2D';
import { BreathParticles, BreathSample } from '../common/BreathParticles';
import { BreathRhythm, nowSeconds } from '../common/BreathRhythm';
import { BreathSkin } from '../common/BreathSkin';

/**
 * 粒子圆，跟屏幕刷新逐帧画。
 * selfBreathing 为 true 时是关于页和首页的那颗：没有字，自己按 4/6 呼吸，裁成圆。
 */
@ComponentV2
export struct BreathCanvas {
  @Param skin: BreathSkin = BreathSkin.TEAL;
  @Param started: number = 0;
  @Param duration: number = BreathRhythm.INHALE_SECONDS;
  @Param inhaling: boolean = true;
  @Param side: number = 228;
  @Param word: string = '';
  @Param wordSize: number = 26;
  @Param selfBreathing: boolean = false;

  private readonly settings: RenderingContextSettings = new RenderingContextSettings(true);
  private readonly ctx: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings);
  private sync?: displaySync.DisplaySync;
  private ready: boolean = false;

  aboutToAppear(): void {
    const sync = displaySync.create();
    const range: ExpectedFrameRateRange = { expected: 60, min: 30, max: 120 };
    sync.setExpectedFrameRateRange(range);
    sync.on('frame', () => this.frame());
    sync.start();
    this.sync = sync;
  }

  aboutToDisappear(): void {
    this.sync?.stop();
    this.sync?.off('frame');
    this.sync = undefined;
  }

  private frame(): void {
    if (!this.ready) {
      return;
    }
    const now = nowSeconds();
    BreathParticles.draw(this.ctx, this.sample(now), now, this.skin, this.side);
  }

  private sample(now: number): BreathSample {
    if (!this.selfBreathing) {
      return BreathParticles.sample(now, this.started, this.duration, this.inhaling);
    }
    const inhale = BreathRhythm.INHALE_SECONDS;
    const cycle = inhale + BreathRhythm.EXHALE_SECONDS;
    const into = now % cycle;
    const breathingIn = into < inhale;
    const local = breathingIn ? into : into - inhale;
    return BreathParticles.sample(now, now - local, breathingIn ? inhale : BreathRhythm.EXHALE_SECONDS, breathingIn);
  }

  build() {
    Stack() {
      Canvas(this.ctx)
        .width(this.side)
        .height(this.side)
        .onReady(() => {
          this.ready = true;
          this.frame();
        })
      if (this.word.length > 0) {
        Text(this.word)
          .fontColor(Color.White)
          .fontSize(this.wordSize)
          .fontWeight(FontWeight.Medium)
          .textShadow({ radius: 12, color: this.skin.glow.css(0.7), offsetX: 0, offsetY: 0 })
      }
    }
    .width(this.side)
    .height(this.side)
    .borderRadius(this.selfBreathing ? this.side / 2 : 0)
    .clip(this.selfBreathing)
  }
}
