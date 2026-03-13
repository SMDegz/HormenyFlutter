import common from '@ohos.app.ability.common';
import { FlutterPage } from '@ohos/flutter_ohos'

let storage = LocalStorage.getShared()
const EVENT_BACK_PRESS = 'EVENT_BACK_PRESS'

@Entry(storage)
@Component
struct Index {
  private context = getContext(this) as common.UIAbilityContext
  @LocalStorageLink('viewId') viewId: string = "";

  build() {
    Column() {
      Tabs() {
        TabContent() {
          FlutterPage({ viewId: this.viewId })
            .gesture(
              GestureGroup(
                GestureMode.Exclusive,
                TapGesture({count: 1}),
                PanGesture({distance: 5})
              ))
        }.tabBar('Flutter')
        TabContent() {
          Text('test')
        }
      }
    }
  }

  onBackPress(): boolean {
    this.context.eventHub.emit(EVENT_BACK_PRESS)
    return true
  }
}