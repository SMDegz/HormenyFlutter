import router from '@ohos.router'

@Entry
@Component
struct Second {
  build() {
    Column() {
      Button("返回flutter页面", {type:ButtonType.Capsule, stateEffect:true})
        .position({x:'50%', y:'100%'})
        .markAnchor({x:'50%', y:'100%'})
        .margin({ bottom:10 })
        .onClick(()=> {
          router.back();
        })
    }
  }
}