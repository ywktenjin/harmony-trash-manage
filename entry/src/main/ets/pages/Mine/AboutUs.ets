import { AppStorageV2 } from '@kit.ArkUI';
import { bundleManager, common, Want } from '@kit.AbilityKit';


export interface  xieyiParmas{
  url:string,
  title:string,
}
@Builder
export function AboutUsBuilder() {
  AboutUs()
}

@Component

export struct AboutUs {
  pathStack: NavPathStack = AppStorageV2.connect(NavPathStack, 'navStack', () => new NavPathStack())!
  name: string = '关于我们';
  @State version: string = ''; // 新增：存储版本号，默认值为"未知版本"
  async about() {
    // 获取应用版本名称
    try {
      const bundleInfo = await bundleManager.getBundleInfoForSelf(bundleManager.BundleFlag.GET_BUNDLE_INFO_WITH_APPLICATION)
      this.version = bundleInfo.versionName
    } catch (error) {
      console.error('Failed to get version name: ' + JSON.stringify(error))
    }
  }
    // 打开反馈页面
    static openFeedbackUrl(){
  try {
    // 使用系统默认浏览器打开反馈页面
    let want: Want = {
      action: "ohos.want.action.viewData",
      entities: ["entity.system.browsable"],
      uri: "https://beian.miit.gov.cn/#/home"
    }
    let context = getContext() as common.UIAbilityContext
    context.startAbility(want)
  } catch (error) {
    console.error("Failed to open feedback URL: " + JSON.stringify(error))
  }
}
aboutToAppear(): void {
  this.about()
}
  build() {
    NavDestination() {
      Column() {
        // 顶部导航栏
        Row() {
          Image($r('app.media.back'))
            .margin({ left: 15 })
            .width(30)
            .height(30)
            .onClick(() => {
              this.pathStack.pop()
            })
          Text('关于我们')
            .fontColor('#2B2B2B')
            .margin({ left: 30 })
            .fontSize(24)
            .fontWeight(500)
            .layoutWeight(1)
        }
        .backgroundColor('#FFFFFF')
        .height(50)
        .width('100%')
        .justifyContent(FlexAlign.Start)
        .border({
          width: { bottom: 1 }, color: '#E6E6E6'
        })

        // 内容区域
        Column() {
          // Logo 区域
          Column() {
            // Logo 图片（使用应用图标）
            Image($r('app.media.app_icon'))
              .width(120)
              .height(120)
              .borderRadius(24)

            // 应用名称
            Text('垃圾分类管家')
              .fontSize(18)
              .fontColor('#2B2B2B')
              .fontWeight(500)
              .margin({ top: 18 })
          }
          .width('100%')
          .padding({ top: 70, bottom: 30 })
          .justifyContent(FlexAlign.Center)
          .alignItems(HorizontalAlign.Center)

          // 列表项区域
          Column() {
            // 用户协议
            Row() {
              Text('用户协议')
                .fontSize(18)
                .fontColor('#2B2B2B')
                .layoutWeight(1)
              Image($r('app.media.right'))
                .width(22)
                .height(22)
            }
            .width('100%')
            .height(64)
            .padding({ left: 28, right: 24 })
            .justifyContent(FlexAlign.SpaceBetween)
            .backgroundColor('#FFFFFF')
            .onClick(() => {
              this.pathStack.pushPathByName('yonghu', {
                url: 'http://privacy.csweimei.cn/user/yhxy.html?appname=垃圾分类管家',
                title: '用户协议'
              } as xieyiParmas)
            })

            // 分割线
            Row()
              .width('100%')
              .height(1)
              .backgroundColor('#F0F0F0')
              .margin({ left: 28 })

            // 隐私政策
            Row() {
              Text('隐私政策')
                .fontSize(18)
                .fontColor('#2B2B2B')
                .layoutWeight(1)
              Image($r('app.media.right'))
                .width(22)
                .height(22)
            }
            .width('100%')
            .height(64)
            .padding({ left: 28, right: 24 })
            .justifyContent(FlexAlign.SpaceBetween)
            .backgroundColor('#FFFFFF')
            .onClick(() => {
              this.pathStack.pushPathByName('yinsi', {
                url: 'http://privacy.csweimei.cn/my/demo_ljfl.html?name=垃圾分类管家',
                title: '隐私协议'
              } as xieyiParmas)
            })

            // 分割线
            Row()
              .width('100%')
              .height(1)
              .backgroundColor('#F0F0F0')
              .margin({ left: 28 })

            // 当前版本
            Row() {
              Text('当前版本')
                .fontSize(18)
                .fontColor('#2B2B2B')
                .layoutWeight(1)
              Text(this.version)
                .fontSize(18)
                .fontColor('#999999')
            }
            .width('100%')
            .height(64)
            .padding({ left: 28, right: 24 })
            .justifyContent(FlexAlign.SpaceBetween)
            .backgroundColor('#FFFFFF')

            // 分割线
            Row()
              .width('100%')
              .height(1)
              .backgroundColor('#F0F0F0')
              .margin({ left: 28 })

            // 客服QQ
            Row() {
              Text('客服QQ')
                .fontSize(18)
                .fontColor('#2B2B2B')
                .layoutWeight(1)
              Text('2162413859')
                .fontSize(18)
                .fontColor('#2b2b2b')
            }
            .width('100%')
            .height(64)
            .padding({ left: 28, right: 24 })
            .justifyContent(FlexAlign.SpaceBetween)
            .backgroundColor('#FFFFFF')
          }
          .width('100%')
          .backgroundColor('#FFFFFF')
          .margin({ top: 0 })

          // 底部备案号
          Text('备案号: 湘ICP备19015265号-16A')
            .fontSize(20)
            .fontWeight(500)
            .fontColor('#2b2b2b')
            .margin({ top: 30, bottom: 40 })
            .onClick(() => {
              AboutUs.openFeedbackUrl()
            })
        }
        .width('100%')
        .layoutWeight(1)
        .backgroundColor('#FFFFFF')
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#FFFFFF')
    }
    .padding({ top: 30 })
    .backgroundColor('#FFFFFF')
    .border({ width: { bottom: 1 }, color: '#E4E4E4' })
    .hideBackButton(true)
    .onReady((ctx: NavDestinationContext) => {
      this.pathStack = ctx.pathStack;
    })
  }
}
