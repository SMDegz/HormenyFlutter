import { FlutterPlugin,
  FlutterPluginBinding } from '@ohos/flutter_ohos/src/main/ets/embedding/engine/plugins/FlutterPlugin';
import { TextureRegistry } from '@ohos/flutter_ohos/src/main/ets/view/TextureRegistry';
import MethodChannel, { MethodCallHandler, MethodResult } from '@ohos/flutter_ohos/src/main/ets/plugin/common/MethodChannel';
import MethodCall from '@ohos/flutter_ohos/src/main/ets/plugin/common/MethodCall';
import Log from '@ohos/flutter_ohos/src/main/ets/util/Log';
import { checkPermissions, reqPermissionsFromUser, permissions } from './PermissionUtil';
import {
  beginConfig,
  getCameraDevices, getCameraInput, getCameraManager, getCaptureSession, getPreviewOutput,
  getSupportedOutputCapability,
  setSessionCameraInput,
  setSessionPreviewOutput,
  startSession
} from './CameraUtil';
import { common, Permissions } from '@kit.AbilityKit';

const TAG = "CameraPlugin";
export class CameraPlugin implements FlutterPlugin, MethodCallHandler {
  private binding: FlutterPluginBinding | null = null;
  private mMethodChannel: MethodChannel | null = null;
  private textureRegistry: TextureRegistry | null = null;
  private textureId: number = -1;
  private surfaceId: number = -1;

  getUniqueClassName(): string {
    return TAG;
  }

  onAttachedToEngine(binding: FlutterPluginBinding): void {
    Log.e(TAG, "CameraPlugin onAttachedToEngine");
    this.binding = binding;
    this.mMethodChannel = new MethodChannel(binding.getBinaryMessenger(), "CameraControlChannel");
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
        this.registerCameraTexture();
        result.success(this.textureId);
        break;
      case "startCamera":
        this.startCamera();
        result.success(null);
        break;
      case "unregisterTexture":
        this.unregisterTexture(call.argument("textureId"));
        result.success(null);
        break;
    }
  }

  getTextureId(): number {
    return this.textureId
  }

  registerCameraTexture(): void {
    Log.i(TAG, "start register Camera texture in flutter engine");
    this.textureId = this.textureRegistry!.getTextureId();
    this.surfaceId = this.textureRegistry!.registerTexture(this.textureId)!.getSurfaceId();
  }

  unregisterTexture(textureId: number): void {
    this.textureRegistry!.unregisterTexture(textureId);
  }

  startCamera() {
    checkPermissions(permissions).then((value: boolean) => {
      if (value) {
        this.startSession();
      } else {
        // 获取权限
        reqPermissionsFromUser(permissions, getContext(this) as Context).then((value: boolean) => {
          if (value) {
            this.startSession();
          } else {
            console.log(`[camera test] 授权失败`);
          }
        });
      }
    });
  }

  startSession() {
    console.log(`[camera test] 已经授权，相机开始拍摄`);
    let cameraManager = getCameraManager(getContext(this) as common.BaseContext);
    let cameraDevices = getCameraDevices(cameraManager);
    let cameraInput = getCameraInput(cameraDevices[0], cameraManager);
    if (cameraInput != null) {
      getSupportedOutputCapability(cameraDevices[0], cameraManager, cameraInput)
        .then((supportedOutputCapability) => {
          if (supportedOutputCapability != undefined) {
            let previewOutput = getPreviewOutput(cameraManager, supportedOutputCapability, this.surfaceId.toString());
            let captureSession = getCaptureSession(cameraManager);
            if (captureSession != undefined && previewOutput != undefined && cameraInput != null) {
              beginConfig(captureSession);
              setSessionCameraInput(captureSession, cameraInput);
              setSessionPreviewOutput(captureSession, previewOutput);
              startSession(captureSession);
            }
          }
        });
    }
  }
}

