import { displaySync } from '@kit.ArkGraphics2D';
import { nowSeconds } from '../common/BreathRhythm';

const VIEWPORT: number = 156;
const SPACING: number = 16;
const SPEED: number = 10;
const FONT_SIZE: number = 13;

/** 关于页的意义。一句一行，太长就在逗号处断开，再匀速慢慢上移；可以上下拖，松开后接着滚。 */
@ComponentV2
export struct RisingLines {
  @Param paragraphs: string[] = [];
  @Local rows: string[] = [];
  @Local offsetY: number = 0;

  private width: number = 0;
  private blockHeight: number = 0;
  private started: number = nowSeconds();
  private pausedAt: number = -1;
  private drag: number = 0;
  private sync?: displaySync.DisplaySync;

  @Monitor('paragraphs')
  onParagraphs(): void {
    this.relayout();
  }

  aboutToAppear(): void {
    const sync = displaySync.create();
    const range: ExpectedFrameRateRange = { expected: 60, min: 30, max: 120 };
    sync.setExpectedFrameRateRange(range);
    sync.on('frame', () => {
      this.offsetY = this.shown(this.pausedAt >= 0 ? this.pausedAt : nowSeconds());
    });
    sync.start();
    this.sync = sync;
  }

  aboutToDisappear(): void {
    this.sync?.stop();
    this.sync?.off('frame');
    this.sync = undefined;
  }

  private relayout(): void {
    if (this.width <= 0) {
      return;
    }
    const ui = this.getUIContext();
    const measure = ui.getMeasureUtils();
    const limit = ui.vp2px(Math.max(120, this.width * 0.7));
    this.rows = splitRows(this.paragraphs, (text: string) => measure.measureText({ textContent: text, fontSize: FONT_SIZE }) <= limit);
  }

  private shown(at: number): number {
    const period = this.blockHeight + SPACING;
    if (period <= 1) {
      return 0;
    }
    const traveled = (Math.max(0, at - this.started) * SPEED) % period;
    let value = (-traveled + this.drag) % period;
    if (value > 0) {
      value -= period;
    }
    return value;
  }

  private finishDrag(): void {
    const period = this.blockHeight + SPACING;
    if (period > 1) {
      let traveled = (-this.shown(nowSeconds())) % period;
      if (traveled < 0) {
        traveled += period;
      }
      this.started = nowSeconds() - traveled / SPEED;
    }
    this.pausedAt = -1;
    this.drag = 0;
  }

  @Builder
  block() {
    Column({ space: SPACING }) {
      Blank().height(VIEWPORT / 2 - SPACING)
      ForEach(this.rows, (row: string) => {
        Text(row)
          .fontSize(FONT_SIZE)
          .lineHeight(19)
          .textAlign(TextAlign.Center)
          .fontColor($r('sys.color.ohos_id_color_text_secondary'))
          .width('100%')
      }, (row: string, index: number) => `${index}-${row}`)
    }
    .width('100%')
  }

  build() {
    Stack({ alignContent: Alignment.Top }) {
      Column({ space: SPACING }) {
        Column() {
          this.block()
        }
        .width('100%')
        .onAreaChange((_: Area, area: Area) => {
          this.blockHeight = Number(area.height);
        })
        this.block()
      }
      .width('100%')
      .translate({ y: this.offsetY })

      Column()
        .width('100%')
        .height(VIEWPORT * 0.16)
        .position({ x: 0, y: VIEWPORT * 0.84 })
        .linearGradient({
          direction: GradientDirection.Bottom,
          colors: [['rgba(0,0,0,0)', 0], [$r('sys.color.ohos_id_color_background'), 1]]
        })
        .hitTestBehavior(HitTestMode.None)
    }
    .width('100%')
    .height(VIEWPORT)
    .clip(true)
    .onAreaChange((_: Area, area: Area) => {
      this.width = Number(area.width);
      this.relayout();
    })
    .gesture(
      PanGesture({ direction: PanDirection.Vertical })
        .onActionStart(() => {
          if (this.pausedAt < 0) {
            this.pausedAt = nowSeconds();
          }
        })
        .onActionUpdate((event: GestureEvent) => {
          this.drag = event.offsetY;
        })
        .onActionEnd(() => this.finishDrag())
        .onActionCancel(() => this.finishDrag())
    )
  }
}

/** 先按句断开。一句比画面宽的七成还长时，再在逗号或冒号处拆开。 */
function splitRows(paragraphs: string[], fits: (text: string) => boolean): string[] {
  const result: string[] = [];
  for (const paragraph of paragraphs) {
    for (const sentence of sentences(paragraph)) {
      for (const line of wrap(sentence, fits)) {
        result.push(line);
      }
    }
  }
  return result;
}

function sentences(paragraph: string): string[] {
  const result: string[] = [];
  let current = '';
  for (const c of paragraph) {
    current += c;
    if ('。！？'.includes(c)) {
      const sentence = current.trim();
      if (sentence.length > 0) {
        result.push(sentence);
      }
      current = '';
    }
  }
  const tail = current.trim();
  if (tail.length > 0) {
    result.push(tail);
  }
  return result;
}

function wrap(sentence: string, fits: (text: string) => boolean): string[] {
  if (fits(sentence)) {
    return [sentence];
  }
  const parts = clauses(sentence);
  if (parts.length <= 1) {
    return [sentence];
  }
  const lines: string[] = [];
  let line = '';
  for (const part of parts) {
    const next = line + part;
    if (line.length === 0 || fits(next)) {
      line = next;
    } else {
      lines.push(line);
      line = part;
    }
  }
  if (line.length > 0) {
    lines.push(line);
  }
  return lines;
}

function clauses(sentence: string): string[] {
  const parts: string[] = [];
  let current = '';
  let depth = 0;
  for (const c of sentence) {
    if ('「『（《'.includes(c)) {
      depth += 1;
    }
    current += c;
    if ('」』）》'.includes(c)) {
      depth = Math.max(0, depth - 1);
    }
    if (depth === 0 && '，：'.includes(c)) {
      parts.push(current);
      current = '';
    }
  }
  if (current.length > 0) {
    parts.push(current);
  }
  return parts;
}
