// ProtocolPage.ets
import router from '@ohos.router';
import webview from '@ohos.web.webview';
import { AppStorageV2, promptAction } from '@kit.ArkUI';
import { xieyiParmas } from '../../bean/TypeBean';


@Builder
export function yonghuBuilder() {
  yonghu();
}
@Component
struct yonghu {
  @State webUrl: string = ''
  @State pageTitle: string = '用户协议'
  @State isLoading: boolean = true
  @State hasError: boolean = false
  webController: webview.WebviewController = new webview.WebviewController()
  pathStack: NavPathStack = AppStorageV2.connect(NavPathStack, 'navStack', () => new NavPathStack())!

  aboutToAppear() {
    const params = router.getParams() as Record<string, string>
    console.info('ProtocolPage params:', JSON.stringify(params))
    if (params) {
      this.webUrl = params['url'] || ''
      this.pageTitle = params['title'] || '用户协议'
      console.info('Loading URL:', this.webUrl)
    }
  }

  build() {
    NavDestination(){
      Column() {
        // 顶部导航栏
        Row() {
          Image($r('app.media.back'))
            .margin({left:20})
            .width(25)
            .onClick(() => {
              this.pathStack.pop()
            })
          Text('用户协议')
            .fontColor('#2B2B2B')
            .margin({ left: 15 })
            .fontSize(22)
            .fontWeight(500)
            .layoutWeight(1)
        }

        .backgroundColor('#FAFAFA')
        .height(80)
        .padding({top:30})
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)
        .border({
          width: { bottom: 1 }, color: '#E6E6E6'
        })
        // .backgroundColor(Color.Red)
        // 加载状态提示
        if (this.isLoading) {
          Text('正在加载协议内容...')
            .fontSize(16)
            .fontColor(Color.Black)
            .textAlign(TextAlign.Center)
            .width('100%')
            .margin({ top: 50 })
        }

        // 错误状态提示
        if (this.hasError) {
          Column() {
            Text('加载协议失败')
              .fontSize(16)
              .fontColor('#FF6B6B')
              .margin({ bottom: 10 })
            Text('请检查网络连接或稍后重试')
              .fontSize(14)
              .fontColor('#DAA520')
          }
          .width('100%')
          .margin({ top: 50 })
          .alignItems(HorizontalAlign.Center)
        }

        // Web组件显示协议内容
        Web({
          src: this.webUrl,
          controller: this.webController
        })
          .width('100%')
          .layoutWeight(1)
          .onPageBegin((event) => {
            console.info('Web page begin loading')
            this.isLoading = true
            this.hasError = false
          })
          .onPageEnd((event) => {
            console.info('Web page end loading')
            this.isLoading = false
          })

      }
      .backgroundColor(Color.White)
      .width('100%')
      .height('100%')
    }.onReady((context: NavDestinationContext) => {
      this.pathStack = context.pathStack;
      // 安全地处理参数，避免空指针异常
      if (context.pathInfo && context.pathInfo.param) {
        let xieyiParams = context.pathInfo.param as xieyiParmas;
        if (xieyiParams) {
          this.webUrl = xieyiParams.url || this.webUrl;
          this.pageTitle = xieyiParams.title || this.pageTitle;
          console.log('加载URL:', this.webUrl);
          console.log('页面标题:', this.pageTitle);
        }
      }
    })
    .hideBackButton(true)
  }
}