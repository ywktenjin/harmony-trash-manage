
import { AppStorageV2 } from '@kit.ArkUI';


@Builder
export function shilajiBuilder(){
  shilaji()// 修正1：标签调用组件
}

@Component
export struct shilaji { // 修正2：移除多余括号
  // 修正3：路由栈初始化为null，不手动new
  pathStack: NavPathStack = AppStorageV2.connect(NavPathStack, 'navStack', () => new NavPathStack())!
  // 优化：设默认标题（或保留空值，跳转时传参）
  name: string = '厨余垃圾';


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
                Image($r('app.media.food_waste'))
                  .width(66)
                  .height(60)
                  .margin({ bottom: 5 ,right:20})
                Row() {
                  Text('厨余垃圾')
                    .fontSize(15)
                    .fontColor('#00B874')
                    .fontWeight(400)
                }.width(66).margin({left:-10})
              }.justifyContent(FlexAlign.Start)
              Row(){
                Text('骨头、菜根、菜叶等食品类废物')
                  .fontSize(14)
                  .fontColor('#3C3C3C')
                  .lineHeight(24)
                  .textAlign(TextAlign.Start)
              }.width(200)
            }.padding({top:20,bottom:20,left:20,right:20})
            .alignItems(VerticalAlign.Top)
            .border({width:2,color:'#00B874' })
            .borderStyle(BorderStyle.Dashed)
            .borderRadius(10)
            Text('厨余垃圾投放指导') .fontSize(16)
              .fontColor('#3C3C3C')
              .lineHeight(24)
              .margin({ top: 25 })
            Text('1、厨余垃圾（餐厨垃圾）应从产生时就与其他类别垃圾分开归类，去除食材食品的包装物，不得混入纸巾餐具、厨房用具等。\n2、餐厨垃圾中的废弃食用油脂，应单独存放、交付餐厨垃圾收集运输单位。\n3、难以生物降解的贝壳、大骨头、毛发等，宜作为其他垃圾投放。\n4、厨余垃圾（餐厨垃圾）滤去水分后再投放。')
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