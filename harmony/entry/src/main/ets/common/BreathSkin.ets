export class Rgb {
  readonly red: number;
  readonly green: number;
  readonly blue: number;

  constructor(red: number, green: number, blue: number) {
    this.red = red;
    this.green = green;
    this.blue = blue;
  }

  css(alpha: number): string {
    return `rgba(${Math.round(this.red * 255)},${Math.round(this.green * 255)},${Math.round(this.blue * 255)},${Math.min(1, Math.max(0, alpha)).toFixed(3)})`;
  }

  mix(other: Rgb, amount: number): Rgb {
    return new Rgb(
      this.red + (other.red - this.red) * amount,
      this.green + (other.green - this.green) * amount,
      this.blue + (other.blue - this.blue) * amount
    );
  }
}

export class BreathSkin {
  readonly key: string;
  readonly glow: Rgb;
  readonly deep: Rgb;
  readonly light: Rgb;
  private readonly zh: string;
  private readonly en: string;

  constructor(key: string, glow: Rgb, deep: Rgb, light: Rgb, zh: string, en: string) {
    this.key = key;
    this.glow = glow;
    this.deep = deep;
    this.light = light;
    this.zh = zh;
    this.en = en;
  }

  label(chinese: boolean): string {
    return chinese ? this.zh : this.en;
  }

  static readonly TEAL: BreathSkin =
    new BreathSkin('teal', new Rgb(0.16, 0.62, 0.66), new Rgb(0.05, 0.40, 0.46), new Rgb(0.74, 0.96, 0.96), '青', 'Teal');
  static readonly VIOLET: BreathSkin =
    new BreathSkin('violet', new Rgb(0.55, 0.32, 0.96), new Rgb(0.48, 0.18, 0.86), new Rgb(0.89, 0.76, 1.0), '紫', 'Violet');
  static readonly AMBER: BreathSkin =
    new BreathSkin('amber', new Rgb(0.90, 0.48, 0.18), new Rgb(0.72, 0.30, 0.08), new Rgb(1.0, 0.86, 0.64), '暖', 'Amber');
  static readonly MOSS: BreathSkin =
    new BreathSkin('moss', new Rgb(0.30, 0.62, 0.36), new Rgb(0.10, 0.40, 0.22), new Rgb(0.78, 0.96, 0.80), '苔', 'Moss');
  static readonly INK: BreathSkin =
    new BreathSkin('ink', new Rgb(0.28, 0.42, 0.58), new Rgb(0.12, 0.20, 0.32), new Rgb(0.78, 0.86, 0.94), '墨', 'Ink');

  static readonly ALL: BreathSkin[] =
    [BreathSkin.TEAL, BreathSkin.VIOLET, BreathSkin.AMBER, BreathSkin.MOSS, BreathSkin.INK];

  static from(key: string): BreathSkin {
    return BreathSkin.ALL.find((skin: BreathSkin) => skin.key === key) ?? BreathSkin.TEAL;
  }
}
