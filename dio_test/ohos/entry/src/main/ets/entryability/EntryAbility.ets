import { FlutterAbility } from '@ohos/flutter_ohos'
import PathProviderPlugin from '@ohos/path_provider/src/main/ets/io/flutter/plugins/pathprovider/PathProviderPlugin'

export default class EntryAbility extends FlutterAbility {
  onFlutterEngineReady(): void {
    super.onFlutterEngineReady()
    this.addPlugin(new PathProviderPlugin())
  }
}