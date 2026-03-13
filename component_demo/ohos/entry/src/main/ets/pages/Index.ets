import IndexPage from '../pages/FlutterIndex'
import router from '@ohos.router'
import ButtonClickMethod from '../model/ButtonClickMethod'

@Entry
@Component
struct Index {

  build() {
      Row() {
        IndexPage()
        Button("跳转原生page", {type: ButtonType.Capsule, stateEffect:true})
          .position({x:'50%', y:'100%'})
          .markAnchor({x:'50%', y:'100%'})
          .margin({ bottom:10 })
          .onClick(() => {
            ButtonClickMethod.toEntryAbilitySecond();
          })
      }
      .height('100%').backgroundColor(Color.Red);
  }
}