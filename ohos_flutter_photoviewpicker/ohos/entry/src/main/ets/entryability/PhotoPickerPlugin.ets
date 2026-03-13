import { MethodCall, MethodCallHandler, MethodChannel, MethodResult } from '@ohos/flutter_ohos';
import common from '@ohos.app.ability.common';
import picker from '@ohos.file.picker';
import { BusinessError } from '@kit.BasicServicesKit';
import { dataSharePredicates } from '@kit.ArkData';
import { photoAccessHelper } from '@kit.MediaLibraryKit';
import fs from '@ohos.file.fs';
import { fileIo } from '@kit.CoreFileKit';
import { fileUri } from '@kit.CoreFileKit';

import {
  FlutterPlugin,
  FlutterPluginBinding
} from '@ohos/flutter_ohos/src/main/ets/embedding/engine/plugins/FlutterPlugin';
import FileUtils from './FileUtils';
import { CameraPermissions } from './CameraPermissions';

import util from '@ohos.util';
import { ArrayList } from '@kit.ArkTS';
import { image } from '@kit.ImageKit';


export const randomAssetID = () => util.generateRandomUUID(true);

export const randomFilename = () => randomAssetID().replace("-", "");

export class PhotoPickerPlugin implements FlutterPlugin, MethodCallHandler {
  private channel?: MethodChannel;
  private context: common.Context = getContext(this);
  private photoPicker = new picker.PhotoViewPicker(this.context);
  private phAccessHelper = photoAccessHelper.getPhotoAccessHelper(getContext(this));
  private permission = new CameraPermissions();
  private photoMap = new Map<string, photoAccessHelper.PhotoAsset>();
  private assetPathMap = new Map<string, string>();
  private thumbnailPathMap = new Map<string, string>();

  getUniqueClassName(): string {
    return 'CustomPlugin';
  }

  onAttachedToEngine(binding: FlutterPluginBinding): void {
    this.channel = new MethodChannel(binding.getBinaryMessenger(), "ohos.flutter.picker/photoviewpicker");
    this.channel.setMethodCallHandler(this);
  }

  onAttachedToAbility(): void {

  }

  async getAllObjects(result: MethodResult) {
    this.permission.requestPermissions(this.context, (code, des) => {
      console.info('getAssets');
      let predicates: dataSharePredicates.DataSharePredicates = new dataSharePredicates.DataSharePredicates();
      let fetchOptions: photoAccessHelper.FetchOptions = {
        fetchColumns: [],
        predicates: predicates
      };

      this.photoMap.clear();
      this.phAccessHelper.getAssets(fetchOptions, async (err, fetchResult) => {
        if (fetchResult !== undefined) {
          console.info('fetchResult success');

          // 查询相册全部图片和视频
          let photoAssetList: Array<photoAccessHelper.PhotoAsset> = await fetchResult.getAllObjects();
          console.info('photoAssetList length: ', photoAssetList.length);

          let assetIds = new Array<string>();
          photoAssetList.forEach((asset: photoAccessHelper.PhotoAsset, index) => {
            console.info('PhotoAsset name: ', asset.displayName);

            assetIds.push(asset.displayName);
            this.photoMap.set(asset.displayName, asset);
          });
          result.success(assetIds);
        } else {
          result.error('0', 'getAssets failed', null);
        }
      });
    })
  }

  getThumbnail(assetId: string, result: MethodResult) {
    let photoAsset: photoAccessHelper.PhotoAsset = this.photoMap.get(assetId)!;

    // 获取文件的缩略图，返回pixelMap，需要将pixelMap写入文件，返回路径给dart层显示
    photoAsset.getThumbnail(async (err, pixelMap) => {
      if (err === undefined) {
        const path = this.context.tempDir + '/thumbnail_' + randomFilename();
        const packOpts: image.PackingOption = { format: "image/jpeg", quality: 100 }
        let file = fileIo.openSync(path, fileIo.OpenMode.CREATE | fileIo.OpenMode.READ_WRITE);
        const imagePacker: image.ImagePacker = image.createImagePacker();
        imagePacker.packToFile(pixelMap, file.fd, packOpts)
          .then(() => {
            this.thumbnailPathMap.set(assetId, path);
            result.success(path);
            console.info('saveThumbnail Succeeded in packing the image to file.');
          }).catch((error: BusinessError) => {
          console.error(`saveThumbnail Failed to pack the image to file.code ${error.code},message is ${error.message}`);
        })
      } else {
        result.error('0', err.message, null);
        console.error(`getThumbnail fail with error: ${err.code}, ${err.message}`);
      }
    });
  }

  // 获取原图路径，将相册图片拷贝到应用沙箱，返回沙箱路径
  getFullImage(id: string, result: MethodResult) {
    const photoAsset: photoAccessHelper.PhotoAsset = this.photoMap.get(id)!;
    const path = FileUtils.getPathFromUri(this.context, photoAsset.uri)!;
    this.assetPathMap.set(id, path);
    result.success(path);
  }

  // 获取媒体文件类型  1-图片 2-视频
  getPhotoType(id:string){
    const photoAsset: photoAccessHelper.PhotoAsset = this.photoMap.get(id)!;
    return photoAsset.photoType.valueOf();
  }

  onMethodCall(call: MethodCall, result: MethodResult): void {

    switch (call.method) {
      case 'getAllImage':
        this.getAllObjects(result);
        break;
      case 'getThumbnail': {
        const id: string = call.argument('assetId');
        const path = this.thumbnailPathMap.get(id);
        if (path) {
          result.success(path);
        } else {
          this.getThumbnail(id, result);
        }
        break;
      }
      case 'getPhotoType':{
        const id: string = call.argument('assetId');
        result.success(this.getPhotoType(id));
      }
      case 'getFullImage': {
        const id: string = call.argument('assetId');
        const path = this.assetPathMap.get(id);
        if (path) {
          result.success(path);
        } else {
          this.getFullImage(id, result);
        }
        break;
      }

    }
  }


  onDetachedFromEngine(binding: FlutterPluginBinding): void {
  }
}