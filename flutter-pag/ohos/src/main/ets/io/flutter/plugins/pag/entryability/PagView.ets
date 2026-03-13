import { PAGFile, PAGImageView, PAGImageViewController, PAGView, PAGViewController } from '@tencent/libpag';
import MethodChannel, {
  MethodCallHandler
} from '@ohos/flutter_ohos/src/main/ets/plugin/common/MethodChannel';
import PlatformView, { Params } from '@ohos/flutter_ohos/src/main/ets/plugin/platform/PlatformView';
import common from '@ohos.app.ability.common';
import { BinaryMessenger } from '@ohos/flutter_ohos/src/main/ets/plugin/common/BinaryMessenger';
import emitter from '@ohos.events.emitter';

enum EnumPagPlayState {
  ePagPlayNull,
  ePagPlayPlaying,
  ePagPlayPause,
  ePagPlayComplete,
  ePagPlayStop
};

interface pagConfig {
  textureId: number|undefined,
  isUsed: boolean,
  assetName?: string,
  url: string|ArrayBuffer,
  type: string,
  autoPlay: boolean,
  initProgress: number,
  repeatCount: number
}

let _nativeStart: String = "start";
let _nativeStop: String = "stop";
let _nativePause:String = "pause";
let _nativeSetProgress:String = "setProgress";
let _nativeRelease: String = "release";
let _nativeGetPointLayer:String = "getLayersUnderPoint";

function notifyEvent (event: string, textureId: number|undefined) {
  let innerEvent: emitter.InnerEvent = { eventId: 0 }
  let eventData: emitter.EventData = {
    data: {
      'type': 'callback',
      "PAGEvent": event,
      'textureId': textureId
    }
  }
  emitter.emit(innerEvent, eventData)
}
class pagLisener {
  textureId: number|undefined;
  constructor(id: number|undefined) {
    this.textureId = id
  }
  onAnimationStart() {
    notifyEvent('onAnimationStart', this.textureId)
  }
  onAnimationEnd() {
    notifyEvent('onAnimationEnd', this.textureId)
  }
  onAnimationCancel() {
    notifyEvent('onAnimationCancel', this.textureId)
  }
  onAnimationRepeat() {
    notifyEvent('onAnimationRepeat', this.textureId)
  }
  onAnimationUpdate() {
    notifyEvent('onAnimationUpdate', this.textureId)
  }
}
@Component
struct PagComponent {
  @Prop params: Params
  pagView: PagView = this.params.platformView as PagView
  @StorageLink('urlList') _urlList: pagConfig[] = []
  @State bkColor: Color = Color.Red
  @State viewController: PAGViewController = new PAGViewController();
  textureId: number | undefined;
  url: string|ArrayBuffer = '';
  type: string = '';
  assetName: string|undefined = ''
  autoPlay: boolean = false;
  initProgress: number = 0;
  repeatCount: number = 0;
  @State show: boolean = true;

  @State isPause: boolean = true;
  @State currentStatus: string = "init";
  aboutToAppear(): void {
    this.textureId = this.pagView.getTextureId();
    this._urlList.forEach((item) => {
      if (!this.url && !this.assetName && this.textureId == item.textureId) {
        this.url = item.url;
        this.assetName = item.assetName;
        this.autoPlay = item.autoPlay;
        this.type = item.type;
        this.initProgress = item.initProgress;
        this.repeatCount = item.repeatCount;
        this.buildComposition()
      }
    })

    this.addEventlisener();
  }
  /**
   * 页面销毁时释放动画资源
   */
  aboutToDisappear(): void {
    console.info('aboutToDisappear');
  }
  async buildComposition() {
    let file = await this.getFileDetail(this.type, this.url);
    this.viewController.setComposition(file);
    this.viewController.setRepeatCount(this.repeatCount);
    this.viewController.setProgress(this.initProgress);
    if (this.autoPlay) {
      this.viewController.play()
    }
    this.viewController.addListener(new WeakRef(new pagLisener(this.textureId)))
  }

  async getFileDetail(type: string, value: string|ArrayBuffer): Promise<PAGFile | null>  {
    if (type == 'url') {
      return await PAGFile.LoadFromPathAsync(value as string);
    } else if (type == 'bytes') {
      return await PAGFile.LoadFromBytes(new Uint8Array(value as ArrayBuffer).buffer);
    }
    let manager = getContext(this).resourceManager;
    return await PAGFile.LoadFromAssets(manager, 'flutter_assets/' + value as string);
  }
  notifyEvent(event: string) {
    let innerEvent: emitter.InnerEvent = { eventId: 0 }
    let eventData: emitter.EventData = {
      data: {
        'type': 'callback',
        "PAGEvent": event,
        'textureId': this.textureId
      }
    }
    emitter.emit(innerEvent, eventData)
  }
  addEventlisener() {
    let innerEvent: emitter.InnerEvent = { eventId: this.textureId as number }
    emitter.on(innerEvent, data => {
      if (data?.data?.type === 'action') {
        switch (data?.data?.pagPlayState) {
          case _nativeStart:
            this.viewController.play();
            break;
          case _nativeStop:
            this.viewController.setProgress(0);
            this.viewController.pause();
            break;
          case _nativePause:
            this.viewController.pause();
            break;
          case _nativeSetProgress:
            this.viewController.setProgress(data?.data?.progress);
            break;
          case _nativeRelease:
            this.show = false;
            this.viewController.freeCache();
            break;
          case _nativeGetPointLayer:
            let innerEvent: emitter.InnerEvent = { eventId: this.textureId as number }
            let layerNames:Array<String> = [];
            let layers = this.viewController.getLayersUnderPoint(data?.data?.x, data?.data?.y);
            layers.forEach(item => {
              layerNames.push(item.layerName());
            })
            let eventData: emitter.EventData = {
              data: {
                'type': _nativeGetPointLayer,
                'list': layerNames
              }
            }
            emitter.emit(innerEvent, eventData)
            break;
        }
      }
    })
  }
  build() {
    Column() {
      if (this.show) {
        PAGView({
          controller: this.viewController
        })
      }
    }.alignItems(HorizontalAlign.Center)
    .justifyContent(FlexAlign.Center)
    .direction(Direction.Ltr)
    .width('100%')
    .height('100%')
  }
}

@Builder
function PagBuilder(params: Params) {
  PagComponent({ params: params })
}

AppStorage.setOrCreate('config', {})

@Observed
export class PagView extends PlatformView implements MethodCallHandler {
  type: string = "test";
  textureId: number;

  index: number = 1;

  constructor(context: common.Context, viewId: number, args: ESObject, message: BinaryMessenger) {
    super();
    // 注册消息通道
    this.textureId = args as number;
  }
  onMethodCall() {

  }
  getView(): WrappedBuilder<[Params]> {
    return new WrappedBuilder(PagBuilder);
  }
  getTextureId(): number {
    return this.textureId;
  }

  dispose(): void {
  }
}