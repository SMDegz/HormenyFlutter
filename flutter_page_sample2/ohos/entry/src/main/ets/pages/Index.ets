import Log from '@ohos/flutter_ohos/src/main/ets/util/Log';
import router from '@ohos.router';

let storage = LocalStorage.getShared()

@Entry(storage)
@Component
struct Index {
  @LocalStorageLink('viewId') viewId: string = "";

  build() {
    Stack() {
      Column() {
        Button('跳转页面1')
          .onClick(() => {
            try {
              router.pushUrl({ url: 'pages/Index1' })
            } catch (err) {
              Log.d("Flutter", "跳转页面1 error ===" + JSON.stringify(err));
            }
          })
        Row().height(30)
      }
    }.width('100%').height('100%').align(Alignment.Bottom)
  }
}
