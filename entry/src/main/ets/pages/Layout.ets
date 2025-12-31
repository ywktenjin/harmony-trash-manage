import { Home } from "./Home"
import { Mine } from "./Mine"
import { AppStorageV2 } from "@kit.ArkUI"
import { checkUpdateAndShowDialog } from "check_app_update"
import { common } from "@kit.AbilityKit"

interface TabClass {
  text: string,
  icon1: Resource,
  icon2: Resource
}

@Builder
export function LayoutBuilder() {
  Layout()
}

@Component
struct Layout {
  @State currentIndex: number = 0
  pathStack: NavPathStack = AppStorageV2.connect(NavPathStack, 'navStack', () => new NavPathStack())!
  tabData: TabClass[] = [
    {text: '首页', icon1: $r('app.media.home_n'), icon2: $r('app.media.home_y')},
    {text: '我的', icon1: $r('app.media.my_n'), icon2: $r('app.media.my_y')}
  ]

  @Builder TabItem(item: TabClass, index: number) {
    Column({ space: 5 }) {
      Image(this.currentIndex === index ? item.icon2 : item.icon1)
        .width(30)
        .height(30)
      Text(item.text)
        .fontSize(14)
        .fontColor(this.currentIndex === index ? '#3DBDFF' : '#999999')
    }
    .width('50%')
    .height(70)
    .justifyContent(FlexAlign.Center)
    .onClick(() => {
      this.currentIndex = index
    })
  }
  aboutToAppear(){
    checkUpdateAndShowDialog(this.getUIContext().getHostContext() as common.UIAbilityContext)
  }
  build() {
    NavDestination() {
      Column() {
        // 主内容区域，根据currentIndex显示不同页面
        Column() {
          if (this.currentIndex === 0) {
            Home()
          } else {
            Mine()
          }
        }
        .width('100%')
        .layoutWeight(1) // 占据剩余空间

        // 底部导航栏
        Row() {
          ForEach(this.tabData, (item: TabClass, index: number) => {
            this.TabItem(item, index)
          })
        }
        .width('100%')
        .height(65)
        .backgroundColor('#FFFFFF')
        .margin({bottom: 28})
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#FFFFFF')
    }
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
    .onReady((context) => {
      this.pathStack = context.pathStack
    })
    .hideBackButton(true)

  }
}