import { preferences } from '@kit.ArkData';
import { UIAbility } from '@kit.AbilityKit';

export class PreferencesUtil {
  static PREF_KEY = 'weather_favorites';
  private static instance: PreferencesUtil;
  private pref: preferences.Preferences | null = null;

  static getInstance(): PreferencesUtil {
    if (!PreferencesUtil.instance) {
      PreferencesUtil.instance = new PreferencesUtil();
    }
    return PreferencesUtil.instance;
  }

  init(context: Context) {
    this.pref = preferences.getPreferencesSync(context, { name: 'WeatherAppPrefs' });
  }

  getFavorites(): string[] {
    if (!this.pref) return [];
    const favoritesStr = this.pref.getSync(PreferencesUtil.PREF_KEY, '[]') as string;
    try {
      return JSON.parse(favoritesStr);
    } catch (e) {
      return [];
    }
  }

  saveFavorites(favorites: string[]) {
    if (!this.pref) return;
    const favoritesStr = JSON.stringify(favorites);
    this.pref.putSync(PreferencesUtil.PREF_KEY, favoritesStr);
    this.pref.flush();
  }
}
