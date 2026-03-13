import { FlutterPlugin, Log, MethodCall, MethodChannel, MethodResult } from "@ohos/flutter_ohos";
import { FlutterPluginBinding } from "@ohos/flutter_ohos/src/main/ets/embedding/engine/plugins/FlutterPlugin";
import { common } from "@kit.AbilityKit";
import { fileIo as fs } from '@kit.CoreFileKit';
import { resourceManager } from "@kit.LocalizationKit";

export class LoadNativeResourcePlugin implements FlutterPlugin{
  private channel?: MethodChannel;
  private context: common.Context | null = null;

  getUniqueClassName(): string {
    return "LoadNativeResourcePlugin";
  }

  onAttachedToEngine(binding: FlutterPluginBinding): void {
    Log.d("EntryAbility", "EntryAbility come in");
    this.context = binding.getApplicationContext();
    this.channel = new MethodChannel(binding.getBinaryMessenger(), "com.example.dev/loadNativeResource");
    this.channel.setMethodCallHandler(this)
  }

  onDetachedFromEngine(binding: FlutterPluginBinding): void {
  }

  onMethodCall(call: MethodCall, result: MethodResult): void {
    switch (call.method) {
      case 'getVideo':
        const resourceMgr : resourceManager.ResourceManager = this.context!.resourceManager;
        let videoName: string = call.argument('resourceName');
        resourceMgr.getRawFileContent(videoName, (err, value) => {
          if (value) {
            let myBuffer: ArrayBufferLike = value.buffer;
            let context = getContext(this); //沙箱路径
            let filePath = context.filesDir + '/' + videoName;
            let file = fs.openSync(filePath, fs.OpenMode.READ_WRITE | fs.OpenMode.CREATE);
            fs.writeSync(file.fd, myBuffer);
            fs.closeSync(file);
            result.success(filePath);
          }else {
            result.error(err.code.toString(), 'Failed to load video', err.message);
          }
        });
        break;
      default:
        result.notImplemented();
        break;
    }
  }
}