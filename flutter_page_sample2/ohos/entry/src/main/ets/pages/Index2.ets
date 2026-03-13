import { FlutterEntry, FlutterPage, FlutterPlugin, FlutterView, Log } from '@ohos/flutter_ohos';
import router from '@ohos.router';
import BatteryPlugin from '../entryability/BatteryPlugin';
import MyFlutterEntry from '../entryability/MyFlutterEntry';

const TAG = "Index2"

@Entry
@Component
struct Index2 {
  private flutterEntry: FlutterEntry | null = null;
  private flutterView?: FlutterView
  private flutterPlugin?: FlutterPlugin

  aboutToAppear() {
    Log.d("Flutter", "Index aboutToAppear===");
    this.flutterEntry = new MyFlutterEntry(getContext(this), router.getParams() as Record<string, Object>)
    this.flutterEntry.aboutToAppear()
    this.flutterView = this.flutterEntry.getFlutterView()
    this.flutterView.addFirstFrameListener(this)
  }

  onFirstFrame() {
    this.flutterPlugin = new BatteryPlugin()
    this.flutterEntry?.getFlutterEngine()?.getPlugins()?.add(this.flutterPlugin)
  }

  aboutToDisappear() {
    Log.d("Flutter", "Index aboutToDisappear===");
    this.flutterEntry?.aboutToDisappear()
    this.flutterEntry?.getFlutterEngine()?.getPlugins()?.remove(this.flutterPlugin?.getUniqueClassName())
  }

  onPageShow() {
    Log.d("Flutter", "Index onPageShow===");
    this.flutterEntry?.onPageShow()
  }

  onPageHide() {
    Log.d("Flutter", "Index onPageHide===");
    this.flutterEntry?.onPageHide()
  }

  build() {
    Stack() {
      FlutterPage({ viewId: this.flutterView?.getId() })
      Column() {
        Button('跳转页面1_1')
          .onClick(() => {
            try {
              router.back()
            } catch (err) {
              Log.d("Flutter", "跳转页面1_1 error ===" + JSON.stringify(err));
            }
          })
        Row().height(30)
        Button('跳转页面1_2')
          .onClick(() => {
            try {
              router.pushUrl({ url: 'pages/Index1' })
            } catch (err) {
              Log.d("Flutter", "跳转页面1_2 error ===" + JSON.stringify(err));
            }
          })
        Row().height(30)
      }
    }.align(Alignment.Bottom)
  }
}
