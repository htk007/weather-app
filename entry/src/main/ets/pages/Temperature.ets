import { Service } from '../viewmodel/Service'
import type Weather from '../model/Interface';
import { HttpUtil } from '../utils/HttpUtil';

@Component
export struct Temperature {
  @Consume('NavPathStack') pageStack: NavPathStack;
  @State item: Weather | null = null;
  @State isFavorite: boolean = false;
  @State isLoading: boolean = true;

  async aboutToAppear() {
    this.item = this.pageStack.getAllPathName().length > 0 ?
      this.pageStack.getParamByName('Temperature')[0] as Weather : null;
    if (this.item) {
      Service.getInstance().temp = this.item.temp; // Mock data fallback
      this.isFavorite = Service.getInstance().isFavorite(this.item.name);

      if (this.item.name !== 'Current Location') {
        const coords = await HttpUtil.geocodeCity(this.item.name);
        if (coords) {
          const liveTemp = await HttpUtil.fetchWeather(coords.lat, coords.lon);
          if (liveTemp !== null) {
            Service.getInstance().temp = liveTemp;
          }
        }
      }
      this.isLoading = false;
    } else {
      this.isLoading = false;
    }
  }

  build() {
    NavDestination() {
      Column() {
        if (this.item) {
          Text(this.item.name).fontSize(20).margin({ bottom: 10 })
        }
        if (this.isLoading) {
          LoadingProgress().width(40).height(40).color(Color.White)
        } else {
          Text(Service.getInstance().temp.toString() + '°C').width('100%').fontSize(50)
          if (Service.getInstance().temp > 15) {
            Image($r('app.media.sunny')).width(40).height(40)
          } else {
            Image($r('app.media.cold')).width(40).height(40)
          }
        }
        Button(this.isFavorite ? 'Unfavorite' : 'Favorite').margin({ top: 10 }).width('80%').onClick(() => {
          if (this.item) {
            Service.getInstance().toggleFavorite(this.item.name);
            this.isFavorite = Service.getInstance().isFavorite(this.item.name);
          }
        })
        Button('Previous Page').margin({ top: 10 }).width('80%').onClick(() => {
          this.pageStack.pop()
        })
      }.justifyContent(FlexAlign.Center).margin({ top: 50 })
    }
    .backgroundColor(Color.Black)
    .width('100%')
    .width('100%')
    .hideTitleBar(true)
    .hideBackButton(true)
    .mode(NavDestinationMode.STANDARD)
  }
}