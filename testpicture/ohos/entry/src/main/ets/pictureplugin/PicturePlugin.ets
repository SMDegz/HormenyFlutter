import { FlutterPlugin,
  FlutterPluginBinding } from '@ohos/flutter_ohos/src/main/ets/embedding/engine/plugins/FlutterPlugin';
import { TextureRegistry } from '@ohos/flutter_ohos/src/main/ets/view/TextureRegistry';
import image from '@ohos.multimedia.image';
import MethodChannel, { MethodCallHandler, MethodResult } from '@ohos/flutter_ohos/src/main/ets/plugin/common/MethodChannel';
import MethodCall from '@ohos/flutter_ohos/src/main/ets/plugin/common/MethodCall';
import Log from '@ohos/flutter_ohos/src/main/ets/util/Log';
import { HashMap } from '@kit.ArkTS';

const TAG = "PicturePlugin";
export class PicturePlugin implements FlutterPlugin, MethodCallHandler {
  private binding: FlutterPluginBinding | null = null;
  private mMethodChannel: MethodChannel | null = null;
  private textureRegistry: TextureRegistry | null = null;
  private pixelMapCache: HashMap<number, image.PixelMap> = new HashMap<number, image.PixelMap>();

  getUniqueClassName(): string {
    return TAG;
  }

  onAttachedToEngine(binding: FlutterPluginBinding): void {
    Log.e(TAG, "PicturePlugin onAttachedToEngine");
    this.binding = binding;binding.getApplicationContext().resourceManager
    this.mMethodChannel = new MethodChannel(binding.getBinaryMessenger(), "PictureChannel");
    this.mMethodChannel.setMethodCallHandler(this);
    this.textureRegistry = binding.getTextureRegistry();

  }

  onDetachedFromEngine(binding: FlutterPluginBinding): void {
    this.binding = null;
    this.mMethodChannel = null;
  }

  onMethodCall(call: MethodCall, result: MethodResult): void {
    let method: string = call.method;
    Log.e(TAG, "Received '" + method + "' message.");
    switch (method) {
      case "registerTexture":
        this.registerPicturePixMap(call.argument("pic")).then((textureId: number) => {
          result.success(textureId);
        }).catch((err: Error) => {
          Log.e(TAG, "method tag1, error: " + JSON.stringify(err));
        })
        break;
      case "unregisterTexture":
        this.unregisterPicturePixelMap(call.argument("textureId"));
        result.success(null);
        break;
    }
  }

  async registerPicturePixMap(pictureName: string) {
    let fileData = await this.binding!.getApplicationContext().resourceManager
        .getRawFileContent(`flutter_assets/${pictureName}`);
    let buffer : ArrayBuffer = fileData?.buffer as ArrayBuffer ?? new ArrayBuffer(0);
    let imageSource : image.ImageSource = image.createImageSource(buffer);
    let imageInfo = await imageSource.getImageInfo();
    Log.d(TAG, "ImageHeight " + imageInfo.size.height);
    let pixelMap = await imageSource.createPixelMap();
    Log.d(TAG, "getPixelBytesNumber " + pixelMap.getPixelBytesNumber());

    let textureId = this.textureRegistry!.registerPixelMap(pixelMap);
    Log.d(TAG, "register textureId= " + textureId);

    this.pixelMapCache.set(textureId, pixelMap);
    return textureId;
  }

  unregisterPicturePixelMap(textureId: number): void {
    let pixelMap = this.pixelMapCache.remove(textureId);
    if (pixelMap) {
      Log.d(TAG, "unregister textureId= " + textureId);
    }
    pixelMap?.release();
    this.textureRegistry!.unregisterTexture(textureId);
  }
}