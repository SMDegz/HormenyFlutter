import common from '@ohos.app.ability.common';
import { FlutterPage } from '@ohos/flutter_ohos';
import router from '@ohos.router';

let storage = LocalStorage.getShared()
const EVENT_BACK_PRESS = 'EVENT_BACK_PRESS'

@Entry(storage)
@Component
struct Page1 {
  private context = getContext(this) as common.UIAbilityContext
  @LocalStorageLink('viewId') viewId: string = "";

  build() {
    Stack({ alignContent: Alignment.Top }) {
      FlutterPage({ viewId: this.viewId })
      Text('Components overlaid above FlutterPage').margin(30)
    }
  }

  onBackPress(): boolean {
    // this.context.eventHub.emit(EVENT_BACK_PRESS)
    router.back()
    return true
  }
}
