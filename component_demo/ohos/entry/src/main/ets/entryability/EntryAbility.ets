import UIAbility from '@ohos.app.ability.UIAbility'
import window from '@ohos.window'

export default class EntryAbility extends UIAbility {
  // onFlutterEngineReady(): void {
  //   super.onFlutterEngineReady()
  //   this.addPlugin(new CustomPlugin())
  // }
  onWindowStageCreate(windowStage: window.WindowStage) {
    windowStage.loadContent('pages/Index');
  }
}
