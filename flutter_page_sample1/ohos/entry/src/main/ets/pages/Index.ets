import router from '@ohos.router';

@Entry
@Component
struct Index {
  @State message: string = "Hello World";

  build() {
    Row() {
      Column() {
        Text(this.message)
        Button('跳转页面1').onClick(() => {
          router.pushUrl({ url: 'pages/Page1' })
            .then(() => {
              this.message = "success"
            })
            .catch(() => {
              this.message = "failed"
            })
        }).margin(10)
        Button('跳转页面2').onClick(() => {
          router.pushUrl({ url: 'pages/Page2' })
        })
      }.width('100%')
    }.height('100%')
  }
}
