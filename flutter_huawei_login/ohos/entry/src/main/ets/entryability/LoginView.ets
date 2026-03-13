/*
* Copyright (c) 2023 Hunan OpenValley Digital Industry Development Co., Ltd.
* Licensed under the Apache License, Version 2.0 (the "License");
* you may not use this file except in compliance with the License.
* You may obtain a copy of the License at
*
*     http://www.apache.org/licenses/LICENSE-2.0
*
* Unless required by applicable law or agreed to in writing, software
* distributed under the License is distributed on an "AS IS" BASIS,
* WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
* See the License for the specific language governing permissions and
* limitations under the License.
*/

import {
  MethodCall,
  MethodChannel,
  MethodCallHandler,
  MethodResult,
  BinaryMessenger,
  StandardMethodCodec,
  PlatformView,
} from '@ohos/flutter_ohos';
import common from '@ohos.app.ability.common';
import authentication from '@hms.core.authentication';
import { LoginWithHuaweiIDButton, loginComponentManager } from '@hms.core.account.LoginComponent';
import { BusinessError } from '@kit.BasicServicesKit';
import { ErrorCode } from './ErrorCode';
import { JSON } from '@kit.ArkTS';
import { Params } from '@ohos/flutter_ohos/src/main/ets/plugin/platform/PlatformView';


class LoginInfo {
  private authCode: string;
  private openID: string;
  private unionID: string;
  private idToken: string;

  constructor(authCode: string, openID: string, unionID: string, idToken: string) {
    this.authCode = authCode;
    this.openID = openID;
    this.unionID = unionID;
    this.idToken = idToken;
  }
}

AppStorage.setOrCreate('agreementStatus', false)
AppStorage.setOrCreate('agreementAndLogin', 0)

@Component
struct ButtonComponent {
  @StorageLink('agreementStatus') @Watch('setAgreementStatus') agreementStatus: boolean = false;
  @StorageLink('agreementAndLogin') @Watch('setAgreementAndLogin') agreementAndLogin: number = 0;
  @Prop params: Params
  customView: LoginView = this.params.platformView as LoginView
  @State bkColor: Color = Color.Red
  // 控制登录中不可点击协议和复选框的状态变量
  @State enableStatus: boolean = true;
  @State controller: loginComponentManager.LoginWithHuaweiIDButtonController =
    new loginComponentManager.LoginWithHuaweiIDButtonController()
      // 需要用户同意协议才能完成华为账号登录，请先设置协议状态为NOT_ACCEPTED，当用户同意协议后设置协议状态为ACCEPTED，才可以完成华为账号登录
      .setAgreementStatus(loginComponentManager.AgreementStatus.NOT_ACCEPTED)
      .onClickLoginWithHuaweiIDButton((error: BusinessError, response: loginComponentManager.HuaweiIDCredential) => {
        // 处理用户点击一键登录按钮逻辑
        this.handleLoginWithHuaweiIDButton(error, response);
      });

  // @Watch 回调
  setAgreementStatus(): void {
    if (this.agreementStatus) {
      this.controller.setAgreementStatus(loginComponentManager.AgreementStatus.ACCEPTED);
    } else {
      this.controller.setAgreementStatus(loginComponentManager.AgreementStatus.NOT_ACCEPTED);
    }
  }

  setAgreementAndLogin() {
    this.enableStatus = false;
    this.agreementStatus = true;
    // 设置协议状态为ACCEPTED
    this.controller.setAgreementStatus(loginComponentManager.AgreementStatus.ACCEPTED);
    // 调用此方法，同意协议与登录一并完成，无需再次点击登录按钮
    this.controller.continueLogin((error: BusinessError) => {

    });
  }

  // 处理点击一键登录后的方法
  handleLoginWithHuaweiIDButton(error: BusinessError | undefined,
    response: loginComponentManager.HuaweiIDCredential) {
    this.enableStatus = false;
    if (error) {
      if (error.code === ErrorCode.ERROR_CODE_NETWORK_ERROR) {
        this.customView.sendMessage(error.code.toString(), '网络未连接');
      } else if (error.code === ErrorCode.ERROR_CODE_AGREEMENT_STATUS_NOT_ACCEPTED) {
        // 未同意协议，弹出协议弹框，推荐使用该回调方式
        this.customView.sendMessage(error.code.toString(), '未同意协议，弹出协议弹框，推荐使用该回调方式');
      } else if (error.code === ErrorCode.ERROR_CODE_LOGIN_OUT) {
        // 提示华为账号未登录
        this.customView.sendMessage(error.code.toString(), '华为账号未登录');
      } else if (error.code === ErrorCode.ERROR_CODE_NOT_SUPPORTED) {
        // 不支持该scopes或permissions提示
        this.customView.sendMessage(error.code.toString(), '不支持该scopes或permissions提示');
      } else {
        // 当前提示系统或服务异常，可根据实际情况处理
        this.customView.sendMessage(error.code.toString(), '当前提示系统或服务异常，可根据实际情况处理');
        // TODO: 其他错误码处理，请参考API中的错误码查看详细错误原因
      }
      this.enableStatus = true;
      return;
    }
    // 登录成功
    let authCode = response.authorizationCode;
    let openID = response.openID;
    let unionID = response.unionID;
    let idToken = response.idToken;
    this.customView.sendMessage('loginSuccess', JSON.stringify(new LoginInfo(authCode, openID, unionID, idToken)));
    this.enableStatus = true;
  }

  build() {
    Column() {
      Column() {
        LoginWithHuaweiIDButton({
          params: {
            style: loginComponentManager.Style.BUTTON_RED,
            loginType: loginComponentManager.LoginType.QUICK_LOGIN,
            supportDarkMode: true
          },
          controller: this.controller
        }).id('login_with_huaweiId_button')
      }
      .backgroundColor(Color.White)
      .height(40)
      .width('100%')
    }
    .backgroundColor(Color.Red)
    .alignItems(HorizontalAlign.Center)
    .justifyContent(FlexAlign.Center)
    .direction(Direction.Ltr)
    .width('100%')
    .height('100%')
  }
}

@Builder
function ButtonBuilder(params: Params) {
  ButtonComponent({ params: params })
}


@Observed
export class LoginView extends PlatformView implements MethodCallHandler {
  methodChannel: MethodChannel;
  index: number = 1;

  constructor(context: common.Context, viewId: number, args: ESObject, message: BinaryMessenger) {
    super();
    // 注册消息通道
    this.methodChannel =
      new MethodChannel(message, `com.example.flutter_login/loginView${viewId}`, StandardMethodCodec.INSTANCE);
    this.methodChannel.setMethodCallHandler(this);

    this.getQuickLoginAnonymousPhone();
  }

  // 获取匿名手机号
  getQuickLoginAnonymousPhone() {
    // 创建授权请求
    let authRequest = new authentication.HuaweiIDProvider().createAuthorizationWithHuaweiIDRequest();
    // 应用请求的用户信息
    authRequest.scopes = ['quickLoginAnonymousPhone', 'openid'];
    // 一键登录场景下，forceAuthorization必须传false
    authRequest.forceAuthorization = false;
    let controller = new authentication.AuthenticationController();
    try {
      controller.executeRequest(authRequest).then((response: authentication.AuthorizationWithHuaweiIDResponse) => {
        // 获取到UnionID、匿名手机号，推荐开发者使用UnionID作为关联信息
        let unionID = response.data?.unionID;
        let quickLoginAnonymousPhone = response.data?.extraInfo?.quickLoginAnonymousPhone as string;

        this.methodChannel.invokeMethod('quickLoginAnonymousPhone', quickLoginAnonymousPhone);
      }).catch((error: BusinessError) => {

      })
    } catch (error) {
    }
  }

  onMethodCall(call: MethodCall, result: MethodResult): void {
    // 接受Dart侧发来的消息
    let method: string = call.method;
    switch (method) {
      case 'setAgreementStatus': {
        let value: boolean = call.args;
        let link1: SubscribedAbstractProperty<boolean> = AppStorage.link('agreementStatus');
        link1.set(value);
        break;
      }
      case 'agreementAndLogin': {
        let value: boolean = call.args;
        let link1: SubscribedAbstractProperty<number> = AppStorage.link('agreementAndLogin');
        link1.set(link1.get() + 1);
        break;
      }
    }
  }


  public sendMessage = (method: string, data: string) => {
    //向Dart侧发送消息
    this.methodChannel.invokeMethod(method, data);
  }

  getView(): WrappedBuilder<[Params]> {
    return new WrappedBuilder(ButtonBuilder);
  }

  dispose(): void {
  }
}