
import { AppStorageV2 } from '@kit.ArkUI';


@Builder
export function youhaiBuilder(){
  youhai()// 修正1：标签调用组件
}

@Component
export struct youhai { // 修正2：移除多余括号
  // 修正3：路由栈初始化为null，不手动new
  pathStack: NavPathStack = AppStorageV2.connect(NavPathStack, 'navStack', () => new NavPathStack())!
  // 优化：设默认标题（或保留空值，跳转时传参）
  name: string = '有害垃圾';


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
                Image($r('app.media.harmful'))
                  .width(66)
                  .height(60)
                  .margin({ bottom: 5 ,right:20})
                Row() {
                  Text('有害垃圾')
                    .fontSize(15)
                    .fontColor('#E03647')
                    .fontWeight(400)
                }.width(66).margin({left:-10})
              }.justifyContent(FlexAlign.Start)
              Row(){
                Text('废电池、废日光灯管、废水银温度计过期药品等')
                  .fontSize(14)
                  .fontColor('#3C3C3C')
                  .lineHeight(24)
                  .textAlign(TextAlign.Start)
              }.width(200)
            }.padding({top:20,bottom:20,left:20,right:20})
            .alignItems(VerticalAlign.Top)
            .border({width:2,color:'#E03647' })
            .borderStyle(BorderStyle.Dashed)
            .borderRadius(10)
            Text('有害垃圾投放指导') .fontSize(16)
              .fontColor('#3C3C3C')
              .lineHeight(24)
              .margin({ top: 25 })
            Text('湿垃圾应从产生时就与其他垃圾分开收集，投放前应尽量滤干，其中：\n1、纯流质的食物垃圾，如：牛奶等，应直接倒入下水口；\n2、有包装物的湿垃圾应将包装物去除后分类投放，包装物应投放到可回收或者干垃圾容器内。\n3、盛放湿垃圾的容器，如塑料袋等，在投放时应去除。')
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