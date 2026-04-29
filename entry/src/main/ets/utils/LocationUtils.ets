import { geoLocationManager } from '@kit.LocationKit';
import { abilityAccessCtrl, Permissions, common } from '@kit.AbilityKit';

export class LocationUtils {
  static async requestPermissions(context: common.UIAbilityContext): Promise<boolean> {
    const atManager = abilityAccessCtrl.createAtManager();
    const permissions: Permissions[] = ['ohos.permission.APPROXIMATELY_LOCATION', 'ohos.permission.LOCATION'];
    try {
      const authResults = await atManager.requestPermissionsFromUser(context, permissions);
      return authResults.authResults.every((result) => result === 0);
    } catch (e) {
      console.error('Failed to request permissions', JSON.stringify(e));
      return false;
    }
  }

  static isLocationEnabled(): boolean {
    try {
      return geoLocationManager.isLocationEnabled();
    } catch (e) {
      return false;
    }
  }

  static async getCurrentLocation(): Promise<{ lat: number, lon: number } | null> {
    try {
      const location = await geoLocationManager.getCurrentLocation();
      return { lat: location.latitude, lon: location.longitude };
    } catch (e) {
      console.error('Failed to get location', JSON.stringify(e));
      return null;
    }
  }
}
