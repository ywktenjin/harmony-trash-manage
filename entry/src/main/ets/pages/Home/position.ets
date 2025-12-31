

import { AppStorageV2,  } from '@kit.ArkUI';
import { showDialogAddress } from '@abner/dialog';
import { CITY_STORAGE_KEY } from '../../common/StorageKeys';

@Builder
export function positionBuilder(){
  positon()// 修正1：标签调用组件
}

interface AddressTitleBarAttribute {
  titleText?: string
}

interface AddressDialogOptions {
  titleBarAttribute?: AddressTitleBarAttribute
  defaultValue?: string[]
  confirmClick?: (value: string[], index: number[]) => void
}

interface ProvinceCity {
  province: string
  city: string
}

@Component
export struct positon { // 修正2：移除多余括号
  // 修正3：路由栈初始化为null，不手动new
  pathStack: NavPathStack = AppStorageV2.connect(NavPathStack, 'navStack', () => new NavPathStack())!
  // 优化：设默认标题（或保留空值，跳转时传参）
  name: string = '切换城市';
  @State currentProvince: string = '湖南省';
  @State currentCity: string = '长沙市';



  aboutToAppear(): void {
    const storedCity = AppStorage.get<string>(CITY_STORAGE_KEY)
    if (storedCity) {
      this.currentCity = storedCity
    }
  }

  build() {
    NavDestination() {
      Column() {
        Row() {
          Image($r('app.media.back'))
            .margin({left:20})
            .width(20)
            .onClick(() => {
              this.pathStack.pop()
            })
          Text('切换城市')
            .letterSpacing(1.1)
            .fontColor('#2B2B2B')
            .margin({ right: 14 ,left:10})
            .fontSize(20)
            .fontWeight(500)
            .layoutWeight(1)
        }
        .backgroundColor('#FFFFFF')
        .height(50)
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)
        // .backgroundColor(Color.Red)
        .border({
          width: { bottom: 1 }, color: '#E6E6E6'
        })
        // 内容区域
        Column() {
          // 当前城市
          Row() {
            Text(`当前已选：${this.currentCity}`)
              .fontSize(16)
              .fontColor('#1F1F1F')
              .margin({ left: 24, top: 24, bottom: 16 })

            // Divider()
            //   .strokeWidth(1)
            //   .color('#F0F0F0')
          }.justifyContent(FlexAlign.Start)
          .border({ width: { bottom: 1 }, color: '#F0F0F0' })

          .width('100%')
          .backgroundColor('#FFFFFF')

          // 热门城市
          Column() {
           Row() {
             Text('热门城市')
               .fontSize(16)
               .fontColor('#2B2B2B')  .margin({ left: 24, top: 20, bottom: 20 })
           }.width('100%')


            Row({ space: 16 }) {
              this.CityTag('北京')
              this.CityTag('上海')
              this.CityTag('广州')
              this.CityTag('深圳')
              this.CityTag('长沙')
            }
            .width('100%')
            .padding({ left: 24, right: 24, bottom: 20 })

            Divider()
              .strokeWidth(1)
              .color('#F0F0F0')
          }
          .backgroundColor('#FFFFFF')

          // 选择城市
          Column() {
            Row() {
              Text('选择城市')
                .fontSize(16)
                .fontColor('#2B2B2B')

              Row() {
                Text(`${this.currentProvince} ${this.currentCity}`)
                  .fontSize(16)
                  .fontColor('#2B2B2B')
                Image($r('app.media.right'))
                  .width(16)
                  .height(16)
                  .margin({ left: 6 })
              }
              .layoutWeight(1)
              .justifyContent(FlexAlign.End)
            }
            .width('100%')
            .padding({ left: 24, right: 24, top: 16, bottom: 16 })
            .border({
              width: { bottom: 1 }, color: '#F0F0F0'
            })
            .onClick(() => {
              const options: AddressDialogOptions = {
                titleBarAttribute: { titleText: '城市地址弹窗' },
                defaultValue: [this.currentProvince, this.currentCity],
                confirmClick: (value: string[], index: number[]) => {
                  if (value && value.length >= 2) {
                    this.currentProvince = value[0];
                    this.currentCity = value[1];
                  }
                }
              }
              showDialogAddress(options)
            })
          }
          .backgroundColor('#FFFFFF')

        }
        .width('100%')
        .backgroundColor('#F8F8F8')
        .layoutWeight(1)

        // 底部按钮
        Column() {
          Button('确定')
            .width('90%')
            .height(48)
            .fontSize(18)
            .fontColor('#FFFFFF')
            .backgroundColor('#1E88FF')
            .borderRadius(24)
            .margin({ top: 12, bottom: 24 })
            .onClick(() => {
              AppStorage.setOrCreate(CITY_STORAGE_KEY, this.currentCity)
              this.pathStack.pop()
            })
        }
        .width('100%')
        .alignItems(HorizontalAlign.Center)
        .backgroundColor('#FFFFFF')

      }.width('100%')
      .backgroundColor('#FFFFFF')

    }

    .padding({top:30})
    .backgroundColor('#FAFAFA')
    .border({ width: { bottom: 1 }, color: '#E4E4E4' })

    .hideBackButton(true) // 隐藏系统默认返回按钮
    .onReady((ctx: NavDestinationContext) => {
      this.pathStack = ctx.pathStack;
    })
  }

  @Builder CityTag(name: string) {
    Text(this.getDisplayName(name))
      .fontSize(13)
      .fontColor('#2B2B2B')
      .backgroundColor('#EDF1FA')
      .borderRadius(16)
      .padding({ left: 14, right: 14, top: 8, bottom: 8 })
      .onClick(() => {
        const provinceInfo: ProvinceCity = this.getProvinceAndCity(name)
        this.currentProvince = provinceInfo.province
        this.currentCity = provinceInfo.city
      })
  }

  private getFullCityName(name: string): string {
    return name.endsWith('市') ? name : `${name}市`
  }

  private getDisplayName(name: string): string {
    const full = this.getFullCityName(name)
    return full.substring(0, full.length - 1)
  }

  private getProvinceAndCity(name: string): ProvinceCity {
    let province: string = this.currentProvince;
    let city: string = this.getFullCityName(name);

    if (name === '北京') {
      province = '';
      city = '北京市';
    } else if (name === '上海') {
      province = '';
      city = '上海市';
    } else if (name === '广州') {
      province = '广东省';
      city = '广州市';
    } else if (name === '广东省') {
      province = '深圳市';
      city = '深圳市';
    } else if (name === '长沙') {
      province = '湖南省';
      city = '长沙市';
    }

    return {
      province: province,
      city: city
    };
  }

}

