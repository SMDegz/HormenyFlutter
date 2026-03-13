import { FlutterEntry, FlutterPage, FlutterView, Log } from '@ohos/flutter_ohos';
import router from '@ohos.router';
import MyFlutterEntry from '../entryability/MyFlutterEntry';

const TAG = "Index1"

@Entry
@Component
struct Index1 {
  private flutterEntry: FlutterEntry | null = null;
  private flutterView?: FlutterView

  aboutToAppear() {
    Log.d("Flutter", "Index aboutToAppear===");
    this.flutterEntry = new MyFlutterEntry(getContext(this))
    this.flutterEntry.aboutToAppear()
    this.flutterView = this.flutterEntry.getFlutterView()
  }

  aboutToDisappear() {
    Log.d("Flutter", "Index aboutToDisappear===");
    this.flutterEntry?.aboutToDisappear()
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
        Button('跳转页面2')
          .onClick(() => {
            try {
              router.pushUrl({ url: 'pages/Index2', params: { route: '/second' } })
            } catch (err) {
              Log.d("Flutter", "跳转页面2 error ===" + JSON.stringify(err));
            }
          })
        Row().height(30)
      }
    }.align(Alignment.Bottom)
  }
}
