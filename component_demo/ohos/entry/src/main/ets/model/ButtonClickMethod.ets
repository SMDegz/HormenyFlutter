import router from '@ohos.router'

class ButtonClickMethod {
  toEntryAbilitySecond() {
    router.pushUrl({
      url: 'pages/Second',
      params: {
      }
    })
  }
}
export default new ButtonClickMethod();