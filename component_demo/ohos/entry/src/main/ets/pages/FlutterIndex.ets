import common from '@ohos.app.ability.common';
import { FlutterPage } from '@ohos/flutter_ohos'
import Log from '@ohos/flutter_ohos/src/main/ets/util/Log'
import { FlutterComponentDelegate } from '@ohos/flutter_ohos/src/main/ets/embedding/ohos/FlutterComopnentDelegate';

const EVENT_BACK_PRESS = 'EVENT_BACK_PRESS'

@Component
export default struct Index {
  private context = getContext(this) as common.UIAbilityContext
  private delegate?: FlutterComponentDelegate | null;

  async aboutToAppear() {
    this.delegate = new FlutterComponentDelegate(this.context);
    await this?.delegate?.init();
  }

  aboutToDisappear() {
    this?.delegate?.release();
  }

  build() {
    Stack() {
      Column() {
        FlutterPage()
      }.onAreaChange(
        (oldValue: Area, newValue: Area) => {
          Log.i("Index", "onAreaChange oldValue:" + JSON.stringify(oldValue) + " newValue:" + JSON.stringify(newValue))
          this?.delegate?.updateView(vp2px(newValue.width as number), vp2px(newValue.height as number));
        }
      )
      .width("50%").height("50%").align(Alignment.Center)
    }.width("100%").height("100%")
  }

  onBackPress(): boolean {
    this.context.eventHub.emit(EVENT_BACK_PRESS)
    return true
  }
}