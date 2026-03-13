import router from '@ohos.router';

@Entry
@Component
struct Index {
  @State message: string = "Hello World";

  build() {
    Row() {
      Column() {
        Text(this.message).margin(10)
      }.width('100%')
    }.height('100%')
  }
}
