/** 吸 4 秒，呼 6 秒，六次。和 macOS、iOS、Android 是同一份节奏，不进设置。 */
export class BreathRhythm {
  static readonly INHALE_SECONDS: number = 4;
  static readonly EXHALE_SECONDS: number = 6;
  static readonly CYCLES: number = 6;
  static readonly DONE_SECONDS: number = 1.2;
}

export enum BreathStep {
  IDLE = 'idle',
  INHALE = 'inhale',
  EXHALE = 'exhale',
  DONE = 'done'
}

/** 秒。粒子游动和阶段起点都用它。 */
export function nowSeconds(): number {
  return Date.now() / 1000;
}
