import { PreferencesUtil } from '../utils/PreferencesUtil';

export class Service {
  temp: number = 0;
  favoriteCities: string[] = [];
  static instance: Service;

  static getInstance() {
    if (!Service.instance) {
      Service.instance = new Service();
      Service.instance.favoriteCities = PreferencesUtil.getInstance().getFavorites();
    }
    return Service.instance;
  }

  toggleFavorite(cityName: string) {
    const index = this.favoriteCities.indexOf(cityName);
    if (index >= 0) {
      this.favoriteCities.splice(index, 1);
    } else {
      this.favoriteCities.push(cityName);
    }
    PreferencesUtil.getInstance().saveFavorites(this.favoriteCities);
  }

  isFavorite(cityName: string): boolean {
    return this.favoriteCities.indexOf(cityName) >= 0;
  }
}