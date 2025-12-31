import { AppStorageV2 } from '@kit.ArkUI';


@Entry
@Component
struct Index {
  // pathStack: NavPathStack = new NavPathStack();
  pathStack: NavPathStack = AppStorageV2.connect(NavPathStack, 'navStack', () => new NavPathStack())!
  build() {
    Stack({ alignContent: Alignment.Start }) {
      Navigation(this.pathStack) {
      }
      .width('100%')
      .height('100%')
      .onAppear(() => {
        this.pathStack.pushPathByName("FirstPage", null, false)
      })
      .hideNavBar(true)

    }
  }
}