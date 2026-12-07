import { preferences } from '@kit.ArkData';
import { i18n } from '@kit.LocalizationKit';

export enum LanguageChoice {
  SYSTEM = 'system',
  ZH = 'zh',
  EN = 'en'
}

export enum ThemeChoice {
  SYSTEM = 'system',
  LIGHT = 'light',
  DARK = 'dark'
}

const LANGUAGE = 'yikou.language';
const THEME = 'yikou.theme';
const SKIN = 'yikou.skin';
const SOUND = 'yikou.soundOn';
const HAPTICS = 'yikou.hapticsOn';

/** 和 macOS 版同样的键名。没存过就是默认值：跟随系统、青、提示音关、触感开。 */
export class Prefs {
  private readonly store: preferences.Preferences;

  constructor(context: Context) {
    this.store = preferences.getPreferencesSync(context, { name: 'yikou' });
  }

  static chinese(choice: LanguageChoice): boolean {
    if (choice === LanguageChoice.ZH) {
      return true;
    }
    if (choice === LanguageChoice.EN) {
      return false;
    }
    return i18n.System.getSystemLanguage().startsWith('zh');
  }

  get language(): LanguageChoice {
    const value = this.string(LANGUAGE);
    return value === LanguageChoice.ZH ? LanguageChoice.ZH : value === LanguageChoice.EN ? LanguageChoice.EN : LanguageChoice.SYSTEM;
  }

  set language(value: LanguageChoice) {
    this.putOrRemove(LANGUAGE, value, value === LanguageChoice.SYSTEM);
  }

  get theme(): ThemeChoice {
    const value = this.string(THEME);
    return value === ThemeChoice.LIGHT ? ThemeChoice.LIGHT : value === ThemeChoice.DARK ? ThemeChoice.DARK : ThemeChoice.SYSTEM;
  }

  set theme(value: ThemeChoice) {
    this.putOrRemove(THEME, value, value === ThemeChoice.SYSTEM);
  }

  get skin(): string {
    return this.string(SKIN);
  }

  set skin(value: string) {
    this.putOrRemove(SKIN, value, value === 'teal');
  }

  get soundOn(): boolean {
    return this.store.getSync(SOUND, false) as boolean;
  }

  set soundOn(value: boolean) {
    this.store.putSync(SOUND, value);
    this.store.flush();
  }

  get hapticsOn(): boolean {
    return this.store.getSync(HAPTICS, true) as boolean;
  }

  set hapticsOn(value: boolean) {
    this.store.putSync(HAPTICS, value);
    this.store.flush();
  }

  private string(key: string): string {
    return this.store.getSync(key, '') as string;
  }

  private putOrRemove(key: string, value: string, isDefault: boolean): void {
    if (isDefault) {
      this.store.deleteSync(key);
    } else {
      this.store.putSync(key, value);
    }
    this.store.flush();
  }
}
