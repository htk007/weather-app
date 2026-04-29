import { http } from '@kit.NetworkKit';

export class HttpUtil {
  static async fetchWeather(lat: number, lon: number): Promise<number | null> {
    const url = `https://api.open-meteo.com/v1/forecast?latitude=${lat}&longitude=${lon}&current_weather=true`;
    const httpRequest = http.createHttp();
    try {
      const result = await httpRequest.request(url, {
        method: http.RequestMethod.GET,
        connectTimeout: 60000,
        readTimeout: 60000,
      });

      if (result.responseCode === 200) {
        const resultData = JSON.parse(result.result as string);
        if (resultData && resultData.current_weather && resultData.current_weather.temperature !== undefined) {
          return Math.round(resultData.current_weather.temperature);
        }
      }
      return null;
    } catch (e) {
      console.error('Failed to fetch weather', JSON.stringify(e));
      return null;
    } finally {
      httpRequest.destroy();
    }
  }

  static async geocodeCity(cityName: string): Promise<{ lat: number, lon: number } | null> {
    const url = `https://geocoding-api.open-meteo.com/v1/search?name=${encodeURIComponent(cityName)}&count=1&language=en&format=json`;
    const httpRequest = http.createHttp();
    try {
      const result = await httpRequest.request(url, {
        method: http.RequestMethod.GET,
        connectTimeout: 60000,
        readTimeout: 60000,
      });

      if (result.responseCode === 200) {
        const resultData = JSON.parse(result.result as string);
        if (resultData && resultData.results && resultData.results.length > 0) {
          const lat = resultData.results[0].latitude;
          const lon = resultData.results[0].longitude;
          return { lat, lon };
        }
      }
      return null;
    } catch (e) {
      console.error('Failed to geocode city', JSON.stringify(e));
      return null;
    } finally {
      httpRequest.destroy();
    }
  }
}
