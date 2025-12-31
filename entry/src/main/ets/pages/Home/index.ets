
import { AppStorageV2} from '@kit.ArkUI'; // 用于提示框反馈
import { ImageTitleBean, UserInfoType } from '../../bean/TypeBean';
import { CITY_STORAGE_KEY, SEARCH_KEYWORDS_KEY } from '../../common/StorageKeys';
import { Permissions } from '@kit.AbilityKit';
import { PermissionManageUtils } from '../../utils/PermissionManageUtils';
import { PermissionUtils } from '../../utils/PermissionUtils';
import { Toast } from '../../utils/Toast';
import { USER_INFO_STORAGE_KEY } from '../../common/StorageKeys';
import { imageRecognitionAreaArray } from './HomeModel';

@Builder

export function HomeBuilder(){
  Home()// 修正1：标签调用组件
}

@Component
export struct Home { // 修正2：移除多余括号

  // 修正3：路由栈初始化为null，不手动new
  pathStack: NavPathStack = AppStorageV2.connect(NavPathStack, 'navStack', () => new NavPathStack())!
  // 优化：设默认标题（或保留空值，跳转时传参）
  name: string = '首页';
  @State value: string = '';
  @StorageLink(CITY_STORAGE_KEY) selectedCity: string = '长沙市';
  @StorageLink('FunctionAreaName') functionAreaName : string = ''   // 功能区域名称
  @StorageLink('FunctionName') functionName : string = ''   // 功能名称
  @StorageLink('CurrentImageRecognitionStyle') currentImageRecognitionStyle: ImageTitleBean | undefined = undefined;   // 当前选中的图像样式
  // @State userInfo: UserInfoType | null = null;
  @State userInfo: UserInfoType | null = null;
  // 动态查询当前有效的 NavPathStack
  private getValidPathStack(): NavPathStack | null {
    try {
      const info = this.queryNavigationInfo();
      return info?.pathStack || null;
    } catch (e) {
      console.error("queryNavigationInfo failed:", e);
      return null;
    }
  }
  // 同时检查文件权限和相机权限
  async checkPermissions() {
    const requiredPermissions: Permissions[] = [
      'ohos.permission.CAMERA',
      'ohos.permission.READ_MEDIA'
    ];

    try {
      if (!PermissionManageUtils.check(requiredPermissions)) {
        const granted = await PermissionManageUtils.request(requiredPermissions);
        if (!granted) {
          // 提示用户手动打开权限
          this.checkSecondPermissions()
        }
      }else{
        // 媒体权限已授予，执行相应的操作
        this.checkSecondPermissions()
      }
    } catch (error) {
      console.error('存储和相机权限检查失败:', error);
    } finally {
      console.info('存储和相机权限检查完成');
    }
  }

  //  二次文件权限和相机权限
  async checkSecondPermissions() {
    PermissionUtils.openGalleryAndCamera(
      (success: string) => {
        console.info('12344')
        this.pathStack.pushPathByName('CameraMainA', null, false);

      },
      (error: string) => {
        // 手动授权失败
        console.error('授权失败: ' + error);
      }
    );
  }

  // 创建功能区域组件
  @Builder
  buildFunctionArea(title: string, dataArray: ImageTitleBean[]) {
    Column() {
      // 标题栏
      Row() {
        Text(title)
          .fontSize(14)
          .fontColor(Color.Black)
          .backgroundColor('#ffffff') // 橙色背景
          .padding({ left: 25, right: 25, top: 20, bottom: 10 })
      }
      .width('100%')
      .justifyContent(FlexAlign.Start)

      // 功能网格
      Grid() {
        ForEach(dataArray, (item: ImageTitleBean) => {
          GridItem() {
            Column({ space: 15 }) {
              // 图标
              Image(item.icon)
                .width(55)
                .height(55)

              // 文字
              Text(item.label)
                .fontSize(12)
                .fontColor('#2b2b2b')
                .textAlign(TextAlign.Center)
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
                .width('100%')
            }
            .width('100%')
            .onClick(() => {
              this.functionAreaName = title
              this.functionName = item.label
              switch (title){
                case '文件处理':
                  this.checkPermissions()
                  break
                case '图像识别':
                  this.currentImageRecognitionStyle = item
                  this.checkPermissions()
                  break
                case '格式转换':
                  this.checkPermissions()
                  break
              }

            })
          }
        })
      }
      .columnsTemplate('1fr 1fr 1fr 1fr 1fr') // 5列网格
      .rowsGap(15)
      .columnsGap(12)
      .width('100%')
      .padding({top: 20, bottom: 20, left: 20, right: 20})
    }
    .width('100%')
  }


  aboutToAppear(): void {

  }

  build() {
    Scroll() {
      Column() {
        Column() {
          Row() {
            Text('垃圾分类管家')
              .fontColor('#2b2b2b')
              .fontSize(24)
              .margin({ top: 50, right: 180 })
              .fontWeight(1)
            Text(this.formatCityLabel(this.selectedCity))
              .fontSize(18)
              .fontColor('#2B2B2B')
              .margin({ top: 50 ,})
              .onClick(() =>{
                this.getValidPathStack()?.pushPathByName('position',null, false)
              })
            Image($r('app.media.down')).width(20).height(20).margin({ top: 50, left: 2 })
          }.width('100%').padding({ left: 20, right: 20 }).alignItems(VerticalAlign.Center)

          Image($r('app.media.banner')).margin({ top: 20 }).height(160).width('90%').borderRadius(20)
          // 图像识别区域
          this.buildFunctionArea('图像识别', imageRecognitionAreaArray)


          // 搜索框
          Column(){
            Row() {
              Image($r('app.media.search'))
                .margin({ left: 5 })
                .width(25)
                .height(25)
              TextInput({ placeholder: '搜索垃圾' })
                .fontSize(14)
                // .layoutWeight(1)
                .margin({ right: 15 })
                .backgroundColor(Color.Transparent)
                .onClick(() =>{
                  this.getValidPathStack()?.pushPathByName('search',null, false)
                })
            }
            .width('100%')
            .height(50)
            .backgroundColor('#FFFFFF')
            .borderRadius(10)
            .border({ color: '#9A9A9A', width: 1 })
            .margin({ top: 20 })
            .alignItems(VerticalAlign.Center)

            // 默认提示词
            Column({ space: 24 }) {
              // 第一行提示词
              Row({ space: 10 }) {
                Button('快递包装袋')
                  .fontSize(13)
                  .fontColor('#2B2B2B')
                  .backgroundColor('#EDF1FA')
                  .borderRadius(10)
                  .height(36)
                  .onClick(() => {
                    this.navigateToSearch('快递包装袋');
                  })
                Button('塑料袋')
                  .fontSize(13)
                  .fontColor('#2B2B2B')
                  .backgroundColor('#EDF1FA')
                  .borderRadius(10)
                  .height(36)
                  .onClick(() => {
                    this.navigateToSearch('塑料袋');
                  })

                Button('快递盒子')
                  .fontSize(13)
                  .fontColor('#2B2B2B')
                  .backgroundColor('#EDF1FA')
                  .borderRadius(10)
                  .height(36)
                  .onClick(() => {
                    this.navigateToSearch('快递盒子');
                  })


                Button('镜子')
                  .fontSize(13)
                  .fontColor('#2B2B2B')
                  .backgroundColor('#EDF1FA')
                  .borderRadius(10)
                  .height(36)
                  .onClick(() => {
                    this.navigateToSearch('镜子');
                  })

              }
              .width('100%')


              // 第二行提示词
              Row({ space: 10 }) {
                Button('核桃壳')
                  .fontSize(13)
                  .fontColor('#2B2B2B')
                  .backgroundColor('#EDF1FA')
                  .borderRadius(10)
                  .height(36)
                  .onClick(() => {
                    this.navigateToSearch('核桃壳');
                  })


                Button('烟盒')
                  .fontSize(13)
                  .fontColor('#2B2B2B')
                  .backgroundColor('#EDF1FA')
                  .borderRadius(10)
                  .height(36)
                  .type(ButtonType.Normal)
                  .onClick(() => {
                    this.navigateToSearch('烟盒');
                  })

                Button('外卖塑料盒')
                  .fontSize(13)
                  .fontColor('#2B2B2B')
                  .backgroundColor('#EDF1FA')
                  .borderRadius(10)
                  .height(36)
                  .onClick(() => {
                    this.navigateToSearch('外卖塑料盒');
                  })


                Button('电池')
                  .fontSize(13)
                  .fontColor('#2B2B2B')
                  .backgroundColor('#EDF1FA')
                  .borderRadius(10)
                  .height(36)
                  .onClick(() => {
                    this.navigateToSearch('电池');
                  })

              }.justifyContent(FlexAlign.Start) .width('100%')

            }
            .width('100%')
            .margin({ top: 30 ,bottom:20})
            .alignItems(HorizontalAlign.Center)
          }.width('96%').borderRadius(10).padding({left:15,right:15,top:15,bottom:15})
          .border({width:1,color:'#e6e6e6'})
          .margin({top:15})

          Image($r('app.media.answer')).height(160).width('90%').borderRadius(20)
            .onClick(()=>{
              this.getValidPathStack()?.pushPathByName('AnswerTest',null, false)
            })
            .margin({top:8})
        }

        Column(){
          Row(){
            Image($r('app.media.other')).height(60).width(60)
            Column(){
              Text('其他垃圾').fontColor('#ffffff').fontSize(16).textAlign(TextAlign.Start)
              Row(){
                Text('砖瓦陶瓷、渣土、卫生间废纸、等难以回收的废弃物')
                  .fontColor('#ffffff')
                  .fontSize(14)
                  .textAlign(TextAlign.Start)
                  .letterSpacing(0.8)
                  .maxLines(3)
              }.width('85%')
            }
            .width('100%')
            .height(60)
            .margin({ left: 10, right: 10 })
            .alignItems(HorizontalAlign.Start)
            .justifyContent(FlexAlign.Center)
          }.padding({top:10,bottom:10,left:10,right:10}).backgroundColor('#CCCD33').margin({bottom:10,top:15})
          .borderRadius(15)
          .onClick(() =>{
            this.getValidPathStack()?.pushPathByName('ganlaji',null, false)
          })
          Row(){
            Image($r('app.media.recoverable')).height(60).width(60)
            Column(){
              Text('可回收物').fontColor('#ffffff').textAlign(TextAlign.Start).fontWeight(1).margin({bottom:10})
              Text('废纸、塑料、玻璃、金属和布料五大类').fontColor('#ffffff').fontSize(14).textAlign(TextAlign.Start)
            }
            .width('100%')
            .height(50)
            .margin({ left: 10 })
            .alignItems(HorizontalAlign.Start)
            .justifyContent(FlexAlign.Center)
          }.padding({top:10,bottom:10,left:10,right:10}).backgroundColor('#2D8DFB').margin({bottom:10})
          .borderRadius(15)
          .onClick(() =>{
            this.getValidPathStack()?.pushPathByName('kehuishou',null, false)
          })
          Row(){
            Image($r('app.media.harmful')).height(60).width(60)
            Column(){
              Text('有害垃圾').fontColor('#ffffff').textAlign(TextAlign.Start).fontWeight(1).margin({bottom:10})
              Text('废电池、废日光灯管、废水银温度计过期药品').fontColor('#ffffff').fontSize(14).textAlign(TextAlign.Start)
            }
            .width('85%')
            .height(60)
            .margin({ left: 10 })
            .alignItems(HorizontalAlign.Start)
            .justifyContent(FlexAlign.Center)
          }.padding({top:10,bottom:10,left:10,right:10}).backgroundColor('#E13648').margin({bottom:10})
          .borderRadius(15)
          .onClick(() =>{
            this.getValidPathStack()?.pushPathByName('youhai',null, false)
          })
          Row(){
            Image($r('app.media.food_waste')).height(60).width(60)
            Column(){
              Row() {
                Text('厨余垃圾').fontColor('#ffffff').textAlign(TextAlign.Start).fontWeight(1)
                  .margin({bottom:10})
              }
              Text('骨头、菜根、菜叶等食品类废物').fontColor('#ffffff').fontSize(14).textAlign(TextAlign.Start)
            }
            .width('100%')
            .height(60)
            .margin({ left: 10 })
            .alignItems(HorizontalAlign.Start)
            .justifyContent(FlexAlign.Center)
          }.padding({top:10,bottom:10,left:10,right:10}).backgroundColor('#00B774').margin({bottom:20})
          .borderRadius(15)
          .onClick(() =>{
            this.getValidPathStack()?.pushPathByName('shilaji',null, false)
          })
        }.width('90%')
      }
      .width('100%')
    }
    .scrollBar(BarState.Off)
  }

  private formatCityLabel(city: string): string {
    if (!city) {
      return ''
    }
    return city.endsWith('市') ? city.slice(0, -1) : city
  }

  // 跳转到搜索页面并传递关键字
  private navigateToSearch(keywords: string): void {
    AppStorage.setOrCreate(SEARCH_KEYWORDS_KEY, keywords);
    this.getValidPathStack()?.pushPathByName('search', null, false);
  }
}
