import type Weather from '../model/Interface';
import { ArcList, ArcListItem, ArcListAttribute, ArcListItemAttribute, LengthMetrics } from '@kit.ArkUI';
import { SearchCity } from '../view/SearchCity';
import { Temperature } from './Temperature';
import { util } from '@kit.ArkTS';
import { Service } from '../viewmodel/Service';
import { LocationUtils } from '../utils/LocationUtils';
import { HttpUtil } from '../utils/HttpUtil';
import { common } from '@kit.AbilityKit';

@Entry
@Component
export struct Index {
  private watchSize: string = '466px';
  private listSize: string = '420px';
  context: UIContext = this.getUIContext();

  @State weatherList: Weather[] = [];
  @State favoriteCities: string[] = [];
  @Provide('NavPathStack') pageStack: NavPathStack = new NavPathStack();
  @State isLocating: boolean = false;
  @State showPermissionPrompt: boolean = false;

  async aboutToAppear() {
    const hostContext = this.getUIContext().getHostContext();
    if (!hostContext) {
      return;
    }

    const data = await hostContext.resourceManager.getRawFileContent(
      'weatherData.json'
    );

    const decoder = new util.TextDecoder();
    const jsonStr = decoder.decodeToString(data);
    this.weatherList = JSON.parse(jsonStr) as Weather[];
    this.updateFavorites();
  }

  onPageShow() {
    this.updateFavorites();
  }

  updateFavorites() {
    this.favoriteCities = [...Service.getInstance().favoriteCities];
  }

  async handleAutoLocate() {
    this.showPermissionPrompt = false;
    this.isLocating = true;
    const context = getContext(this) as common.UIAbilityContext;
    const hasPermission = await LocationUtils.requestPermissions(context);
    if (!hasPermission) {
      this.isLocating = false;
      return;
    }

    if (!LocationUtils.isLocationEnabled()) {
      this.isLocating = false;
      return;
    }

    const coords = await LocationUtils.getCurrentLocation();
    if (coords) {
      // Create a dummy Weather object to pass to the Temperature page
      const autoCity: Weather = {
        name: 'Current Location',
        temp: 0 // Will be fetched in Temperature page based on coordinates if we modify it, or we fetch here
      };

      const liveTemp = await HttpUtil.fetchWeather(coords.lat, coords.lon);
      if (liveTemp !== null) {
        autoCity.temp = liveTemp;
        this.pageStack.pushPathByName('Temperature', autoCity);
      }
    }
    this.isLocating = false;
  }

  @Builder
  PagesMap(name: string) {
    if (name === 'Temperature') {
      Temperature();
    }
  }

  @Builder
  PermissionPrompt() {
    Column() {
      Text('Location Required')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .margin({ bottom: 10 })
      Text('We need your location to find the weather near you. Please grant permission on the next screen.')
        .fontSize(16)
        .textAlign(TextAlign.Center)
        .margin({ bottom: 20 })
      Row() {
        Button('Cancel').onClick(() => { this.showPermissionPrompt = false; }).margin({ right: 10 })
        Button('Continue').onClick(() => { this.handleAutoLocate(); })
      }
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .backgroundColor(Color.Black)
  }

  build() {
    Navigation(this.pageStack) {
      if (this.showPermissionPrompt) {
        this.PermissionPrompt()
      } else {
        Column() {
          Text('CITY LIST')
            .fontSize(20)
            .fontWeight(FontWeight.Bolder)
            .margin({ top: 20 });

          SearchCity().height('15%').width('90%');

          Button(this.isLocating ? 'Locating...' : 'Auto-Locate')
            .width('80%')
            .height(40)
            .margin({ bottom: 10 })
            .onClick(() => {
              if (!this.isLocating) {
                this.showPermissionPrompt = true;
              }
            });

          ArcList({ initialIndex: 0 }) {
            ForEach(this.weatherList, (item: Weather) => {
              ArcListItem() {
                Button() {
                  Temp({ name: item.name, isFavorite: this.favoriteCities.indexOf(item.name) >= 0 });
                }
                .onClick(() => {
                  this.pageStack.pushPathByName('Temperature', item);
                });
              }.align(Alignment.Center);
            }, (item: Weather) => item.name)
          }
          .width(this.listSize)
          .height('60%')
          .space(LengthMetrics.px(10));
        }
        .justifyContent(FlexAlign.Center);
      }
    }
    .width(this.watchSize)
    .height(this.watchSize)
    .mode(NavigationMode.Stack)
    .hideTitleBar(true)
    .navDestination(this.PagesMap)
    .hideBackButton(true)
    .ignoreLayoutSafeArea();
  }
}

@Component
struct Temp {
  name: string = '';
  @Prop isFavorite: boolean = false;

  build() {
    Row() {
      Text(this.name)
        .width('70%')
        .height(40)
        .margin(5);
      if (this.isFavorite) {
        Text('⭐').fontSize(20).margin({ left: 5 })
      }
    }
  }
}
