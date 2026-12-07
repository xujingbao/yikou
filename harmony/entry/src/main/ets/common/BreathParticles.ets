import { BreathSkin } from './BreathSkin';

export class BreathSample {
  readonly elapsed: number;
  readonly span: number;
  readonly fill: number;
  readonly inhaling: boolean;

  constructor(elapsed: number, span: number, fill: number, inhaling: boolean) {
    this.elapsed = elapsed;
    this.span = span;
    this.fill = fill;
    this.inhaling = inhaling;
  }
}

class Particle {
  readonly angle: number;
  readonly base: number;
  readonly size: number;
  readonly lag: number;
  readonly tone: number;
  readonly alpha: number;
  readonly seed: number;

  constructor(angle: number, base: number, size: number, lag: number, tone: number, alpha: number, seed: number) {
    this.angle = angle;
    this.base = base;
    this.size = size;
    this.lag = lag;
    this.tone = tone;
    this.alpha = alpha;
    this.seed = seed;
  }
}

const BASE: number = 228;
const MASK64: bigint = BigInt('0xFFFFFFFFFFFFFFFF');
const MULTIPLIER: bigint = BigInt('6364136223846793005');

/** 与 Swift 版相同的种子和线性同余序列，粒子形状三端一致。 */
function makeParticles(): Particle[] {
  let state: bigint = BigInt('0xA17E3C2DC0FF');
  const unit = (): number => {
    state = (state * MULTIPLIER + BigInt(1)) & MASK64;
    return Number(state >> BigInt(33)) / 2147483648;
  };
  const items: Particle[] = [];
  for (let index = 0; index < 320; index++) {
    const dust = index >= 220;
    const lobe = Math.floor(unit() * 5);
    const angle = dust ? unit() * 2 * Math.PI : lobe * 1.31 + 0.4 + (unit() - 0.5) * 1.45;
    const reach = dust ? Math.sqrt(unit()) : Math.min(1, Math.max(0.05, 0.18 + unit() * 0.78));
    const size = dust ? 0.7 + unit() * 1.2 : 1.5 + unit() * unit() * 4.6;
    const lag = unit() * 0.62;
    const tone = 0.28 + unit() * 0.72;
    const alpha = dust ? 0.4 + unit() * 0.45 : 0.32 + unit() * 0.58;
    const seed = unit() * 24;
    items.push(new Particle(angle, reach, size, lag, tone, alpha, seed));
  }
  return items;
}

const PARTICLES: Particle[] = makeParticles();

/** 慢起、中段展开、到顶停住。吸气和呼气都走这条曲线。 */
function ease(t: number): number {
  return 0.5 - 0.5 * Math.cos(Math.min(1, Math.max(0, t)) * Math.PI);
}

function lerp(from: number, to: number, t: number): number {
  return from + (to - from) * t;
}

function smooth(t: number): number {
  const x = Math.min(1, Math.max(0, t));
  return x * x * (3 - 2 * x);
}

function particleFill(sample: BreathSample, lag: number): number {
  const shaped = ease(Math.min(1, Math.max(0, sample.elapsed - lag) / sample.span));
  const value = sample.inhaling ? shaped : 1 - shaped;
  const remain = sample.span - sample.elapsed;
  const settle = 0.55;
  if (remain >= settle) {
    return value;
  }
  const end = sample.inhaling ? 1 : 0;
  return value + (end - value) * ease((settle - remain) / settle);
}

/** 粒子跟着吸气散开、呼气收回。尺寸以 228 为基准等比缩放。 */
export class BreathParticles {
  static sample(now: number, started: number, duration: number, inhaling: boolean): BreathSample {
    const elapsed = Math.max(0, now - started);
    const span = Math.max(duration, 0.01);
    const shaped = ease(Math.min(1, elapsed / span));
    return new BreathSample(elapsed, span, inhaling ? shaped : 1 - shaped, inhaling);
  }

  static draw(ctx: CanvasRenderingContext2D, sample: BreathSample, clock: number, skin: BreathSkin, side: number): void {
    const k = side / BASE;
    const center = side / 2;
    ctx.clearRect(0, 0, side, side);

    const field = lerp(72, 116, sample.fill) * k;
    const gradient = ctx.createRadialGradient(center, center, 4 * k, center, center, field);
    gradient.addColorStop(0, skin.glow.css(0.16 + 0.34 * sample.fill));
    gradient.addColorStop(1, skin.glow.css(0));
    ctx.fillStyle = gradient;
    ctx.beginPath();
    ctx.arc(center, center, field, 0, Math.PI * 2);
    ctx.fill();

    for (const particle of PARTICLES) {
      const own = particleFill(sample, particle.lag);
      const rate = 0.28 + (particle.seed / 24) * 0.62;
      const breathe = lerp(0.46, 1, own);
      const radial = 1 + 0.055 * Math.sin(clock * rate + particle.seed * 0.37);
      const reach = particle.base * 104 * breathe * radial;
      const angle = particle.angle + Math.sin(clock * rate * 0.55 + particle.seed) * 0.22;
      const drift = Math.sin(clock * rate + particle.seed) * 6.5;
      const driftY = Math.cos(clock * rate * 0.83 + particle.seed * 1.15) * 6.5;
      const x = center + Math.cos(angle) * reach * k + drift * k;
      const y = center + Math.sin(angle) * reach * k + driftY * k;
      const delta = Math.abs(particle.base - sample.fill);
      const near = Math.exp(-(delta * delta) / 0.10);
      const pocket = smooth(reach / 36);
      const twinkle = 0.78 + 0.22 * Math.sin(clock * rate * 1.15 + particle.seed * 0.8);
      const alpha = particle.alpha * (0.36 + 0.64 * near) * (0.42 + 0.58 * pocket) * twinkle;
      const pulse = 0.94 + 0.06 * Math.sin(clock * rate * 1.3 + particle.seed);
      const radius = particle.size * lerp(0.78, 1.28, own) * pulse * k / 2;
      ctx.fillStyle = skin.deep.mix(skin.light, particle.tone).css(alpha);
      ctx.beginPath();
      ctx.arc(x, y, radius, 0, Math.PI * 2);
      ctx.fill();
    }
  }
}
