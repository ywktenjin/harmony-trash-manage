import { AppStorageV2, promptAction } from '@kit.ArkUI';

@Builder
export function MyOrderBuilder() {
  MyOrder()
}

// 订单状态枚举
enum OrderStatus {
  ALL = 0,        // 全部
  RECEIVED = 1,   // 已接单
  SHIPPED = 2,    // 已发货
  COMPLETED = 3   // 已完成
}

@Component
export struct MyOrder {
  pathStack: NavPathStack = AppStorageV2.connect(NavPathStack, 'navStack', () => new NavPathStack())!
  name: string = '我的订单';
  
  // 当前选中的订单状态
  @State currentStatus: OrderStatus = OrderStatus.ALL;

  build() {
    NavDestination() {
      Column() {
        // 顶部导航栏
        Row() {
          Image($r('app.media.back'))
            .margin({ left: 15 })
            .width(25)
            .height(25)
            .onClick(() => {
              this.pathStack.pop()
            })
          Text('我的订单')
            .fontColor('#2B2B2B')
            .margin({ left: 30 })
            .fontSize(20)
            .fontWeight(400)
            .layoutWeight(1)
        }
        .backgroundColor('#FFFFFF')
        .height(50)
        .width('100%')
        .justifyContent(FlexAlign.Start)
        .border({
          width: { bottom: 1 }, color: '#E6E6E6'
        })

        // 标签页区域
        Row() {
          // 全部
          this.buildTabItem(OrderStatus.ALL, '全部')
          // 已接单
          this.buildTabItem(OrderStatus.RECEIVED, '已接单')
          // 已发货
          this.buildTabItem(OrderStatus.SHIPPED, '已发货')
          // 已完成
          this.buildTabItem(OrderStatus.COMPLETED, '已完成')
        }
        .width('100%')
        .height(120)
        .padding({ left: 20, right: 20, top: 12, bottom: 12 })
        .justifyContent(FlexAlign.SpaceBetween)
        .backgroundColor('#FAFAFA')

        // 内容区域
        Column() {
          // 这里可以添加订单列表内容
          // 根据 currentStatus 显示对应的订单
        }
        .width('100%')
        .layoutWeight(1)
        .backgroundColor('#FAFAFA')

      }
      .width('100%')
      .height('100%')
      .backgroundColor('#FAFAFA')
    }
    .padding({ top: 30 })
    .backgroundColor('#FAFAFA')
    .border({ width: { bottom: 1 }, color: '#E4E4E4' })
    .hideBackButton(true)
    .onReady((ctx: NavDestinationContext) => {
      this.pathStack = ctx.pathStack;
    })
  }

  // 获取图标资源（未选中状态使用指定的图标）
  getIconResource(status: OrderStatus): Resource {
    switch (status) {
      case OrderStatus.ALL:
        return $r('app.media.order_p');
      case OrderStatus.RECEIVED:
        return $r('app.media.icon_jiedan1');
      case OrderStatus.SHIPPED:
        return $r('app.media.icon_fahuo1');
      case OrderStatus.COMPLETED:
        return $r('app.media.icon_wancheng1');
      default:
        return $r('app.media.order_p');
    }
  }

  // 构建标签页项
  @Builder
  buildTabItem(status: OrderStatus, label: string) {
    Column() {
      // 图标容器
      Row() {
        Image(this.getIconResource(status))
          .width(42)
          .height(42)
          .objectFit(ImageFit.Contain)
      }
      .width(72)
      .height(72)
      .justifyContent(FlexAlign.Center)
      .borderRadius(10)
      .backgroundColor(this.currentStatus === status ? '#1E87FF' : Color.Transparent)

      // 标签文字
      Text(label)
        .fontSize(16)
        .fontColor(this.currentStatus === status ? '#1E87FF' : '#333333')
        .margin({ top: 16 })
        .fontWeight(this.currentStatus === status ? 500 : 400)
    }
    .justifyContent(FlexAlign.Center)
    .onClick(() => {
      this.currentStatus = status;
      // 这里可以添加切换订单列表的逻辑
    })
  }
}
