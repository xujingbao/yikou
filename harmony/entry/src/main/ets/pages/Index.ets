import { BreathSession } from '../common/BreathSession';
import { AboutView } from '../components/AboutView';
import { HomeView } from '../components/HomeView';
import { SessionView } from '../components/SessionView';
import { SettingsView } from '../components/SettingsView';

enum Screen {
  HOME = 'home',
  SETTINGS = 'settings',
  ABOUT = 'about'
}

@Entry
@ComponentV2
struct Index {
  @Local session: BreathSession = BreathSession.shared;
  @Local screen: Screen = Screen.HOME;

  onBackPress(): boolean {
    if (this.session.presented) {
      this.session.stop();
      return true;
    }
    if (this.screen === Screen.ABOUT) {
      this.screen = Screen.SETTINGS;
      return true;
    }
    if (this.screen === Screen.SETTINGS) {
      this.screen = Screen.HOME;
      return true;
    }
    return false;
  }

  build() {
    Stack() {
      if (this.session.presented) {
        SessionView({ session: this.session })
      } else if (this.screen === Screen.SETTINGS) {
        SettingsView({
          session: this.session,
          onAbout: () => {
            this.screen = Screen.ABOUT;
          },
          onBack: () => {
            this.screen = Screen.HOME;
          }
        })
      } else if (this.screen === Screen.ABOUT) {
        AboutView({
          session: this.session,
          onBack: () => {
            this.screen = Screen.SETTINGS;
          }
        })
      } else {
        HomeView({
          session: this.session,
          onSettings: () => {
            this.screen = Screen.SETTINGS;
          }
        })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('sys.color.ohos_id_color_background'))
  }
}
