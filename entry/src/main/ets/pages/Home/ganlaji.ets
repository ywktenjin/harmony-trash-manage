
import { AppStorageV2 } from '@kit.ArkUI';


@Builder
export function ganlajiBuilder(){
  ganlaji()// 修正1：标签调用组件
}

@Component
export struct ganlaji { // 修正2：移除多余括号
  // 修正3：路由栈初始化为null，不手动new
  pathStack: NavPathStack = AppStorageV2.connect(NavPathStack, 'navStack', () => new NavPathStack())!
  // 优化：设默认标题（或保留空值，跳转时传参）
  name: string = '干垃圾';


  build() {
    NavDestination() {
      Column() {
        Row() {
          Image($r('app.media.back'))
            .margin({left:20})
            .width(25)
            .onClick(() => {
              this.pathStack.pop()
            })
          Text('详情')
            .fontColor('#2B2B2B')
            .margin({ left: 35 })
            .fontSize(22)
            .fontWeight(500)
            .layoutWeight(1)
        }
        .backgroundColor('#FFFFFF')
        .height(50)
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)
        // .backgroundColor(Color.Red)

        // 内容区域
          Column() {
            Column() {
              Row(){
                Column(){
                  Image($r('app.media.other'))
                    .width(66)
                    .height(60)
                    .margin({ bottom: 5 ,right:20})
                  Row() {
                    Text('其他垃圾')
                      .fontSize(15)
                      .fontColor('#CDCD30')
                      .fontWeight(400)
                  }.width(66).margin({left:-10})
                }.justifyContent(FlexAlign.Start)
                Row(){
                  Text('砖瓦陶瓷、渣土、卫生间废纸、等难以回收的废弃物')
                  .fontSize(14)
                  .fontColor('#3C3C3C')
                  .lineHeight(24)
                  .textAlign(TextAlign.Start)
                }.width(200)
              }.padding({top:20,bottom:20,left:20,right:20})
              .alignItems(VerticalAlign.Top)
                .border({width:2,color:'#CDCD30' })
                .borderStyle(BorderStyle.Dashed)
              .borderRadius(10)
                Text('其他垃圾投放指导') .fontSize(16)
                  .fontColor('#3C3C3C')
                  .lineHeight(24)
                  .margin({ top: 25 })
              Text('禁止混投。干垃圾应投入干垃圾收集容器，并保持周边环境整洁。')
                .fontSize(16)
                .fontColor('#3C3C3C')
                .lineHeight(30)
                .margin({ top: 18 })
            }
            .width('100%')
            .padding({ left: 20, right: 20, top: 3, bottom: 48 })
          }
          .width('100%')
      }.width('100%')

    }

    .padding({top:30})
    .backgroundColor('#FFFFFF')
    .border({ width: { bottom: 1 }, color: '#E4E4E4' })

    .hideBackButton(true) // 隐藏系统默认返回按钮
    .onReady((ctx: NavDestinationContext) => {
      this.pathStack = ctx.pathStack;
    })
  }

}