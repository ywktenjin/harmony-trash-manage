import { AppStorageV2 } from "@kit.ArkUI"
import PhotoIdentifyService from "../../api/PhotoIdentifyService"
import GlobalModel from "../../model/GlobalModel"
import { util } from "@kit.ArkTS";
import { fileIo as fs } from '@kit.CoreFileKit';
import { ImageTitleBean, FileInfo, UserInfoType } from "../../bean/TypeBean";
import { BaiDuIdentifyResContentItem, CarIdentifyResponse, CarIdentifyResult } from "../../bean/photoIdentifyServiceBean/GetPhotoTokenBean";
import { FileOperationsUtils } from "../../utils/FileOperationsUtils";
import { common } from "@kit.AbilityKit";
import { PreferencesUtil } from "@pura/harmony-utils";
import { updateUserInfoOther } from "../../api/AxiosService";
import { AxiosError, AxiosResponse } from "@ohos/axios";

@Builder
export function ImageRecognitionResultBuilder() {
  ImageRecognitionResult()
}

@Component
export default struct ImageRecognitionResult {

  @State imgOcrTypeList: string[] = []
  @State recognitionResults: BaiDuIdentifyResContentItem[] = []  // 识别结果列表
  @State carIdentifyResults: CarIdentifyResult[] = []  // 车辆识别结果列表
  @State carColorResult: string = ''  // 车辆颜色
  @State carLocationResult: string = ''  // 车辆位置信息
  @State isCarIdentifying: boolean = false  // 车辆识别是否正在进行中
  @StorageLink('UserInfoData') userInfoData : UserInfoType | null =  PreferencesUtil.getSync('UserInfoData',null) as UserInfoType
  @StorageLink('PixelMapChangeBase64') pixelMapChangeBase64 : string = ''
  @StorageLink('CurrentImageRecognitionStyle') currentImageRecognitionStyle: ImageTitleBean | undefined = undefined;   // 当前选中的图像样式
  @StorageLink('SavedImageRecognitionResult') savedImageRecognitionResult: string = ''  // 保存的图像识别结果
  @StorageLink('IsFromMinePage') isFromMinePage: boolean = false  // 是否从Mine页面进入
  photoIdentifyService: PhotoIdentifyService = new PhotoIdentifyService()
  pathStack : NavPathStack = AppStorageV2.connect(NavPathStack,'navStack',() => new NavPathStack())!
  globalData: GlobalModel = AppStorageV2.connect(GlobalModel,'globalModel',() => new GlobalModel())!

  // 使用正确的生命周期方法
  aboutToAppear() {
    //  更新用户使用信息
    updateUserInfoOther({
      account: this.userInfoData?.user_id?.toString() as string,
      scanSum: 1
    }).then((res: AxiosResponse) => {
      console.log('更新成功',JSON.stringify( res))

    }).catch((e: AxiosError) => {
      console.log('更新失败',e)
    })

    // 判断是否从Mine页面进入（查看已保存的结果）
    if (this.isFromMinePage && this.savedImageRecognitionResult) {
      // 从Mine页面进入，加载已保存的识别结果
      try {
        const savedResult: CarIdentifyResponse | BaiDuIdentifyResContentItem[] = JSON.parse(this.savedImageRecognitionResult)
        if (this.currentImageRecognitionStyle?.label == '车型识别') {
          // 车辆识别结果
          const carResult = savedResult as CarIdentifyResponse
          if (carResult.result && Array.isArray(carResult.result)) {
            this.carIdentifyResults = carResult.result
            this.carColorResult = carResult.color_result || ''
            if (carResult.location_result) {
              this.carLocationResult = `位置: (${carResult.location_result.left}, ${carResult.location_result.top}), 尺寸: ${carResult.location_result.width}x${carResult.location_result.height}`
            }
          }
        } else {
          // 其他识别结果
          const imageResult = savedResult as BaiDuIdentifyResContentItem[]
          if (Array.isArray(imageResult)) {
            this.recognitionResults = imageResult
          }
        }
        // 设置图片
        if (this.pixelMapChangeBase64) {
          this.globalData.photoBase64 = this.pixelMapChangeBase64
        }
        // 重置标志
        this.isFromMinePage = false
        AppStorage.setOrCreate('IsFromMinePage', false)
        this.savedImageRecognitionResult = ''
        AppStorage.setOrCreate('SavedImageRecognitionResult', '')
        return
      } catch (e) {
        console.error('加载保存的识别结果失败:', e)
      }
    }

    // 判断是否从图库选择
    if(this.globalData.isFromGallery){
      // 将图库选择来的图片转为base64
      this.globalData.photoBase64 = 'data:image/jpeg;base64,' + this.arrayBuffer2Base64(this.readUserPhoto2ArrayBuffer())
      console.info('this.photoBase64结果:' + this.globalData.photoBase64)
    }else {
      this.globalData.photoBase64 = this.pixelMapChangeBase64
      console.info('this.photoBase64结果11119999:' + this.globalData.photoBase64)
    }

    if(this.currentImageRecognitionStyle?.label == '车型识别'){
      // 开始识别，显示加载动画
      this.isCarIdentifying = true
      
      // 刷新百度token(车型识别)
      this.photoIdentifyService.IDCordIdentifyA().then((token) => {
        console.info('图像识别token:' + token)
        this.globalData.BaiduImgToken = token
        this.imgOcrTypeList.push(this.currentImageRecognitionStyle?.scenes as string)

        this.photoIdentifyService.CarBaiDuIdentify(token, this.globalData.photoBase64).then((result: CarIdentifyResponse) => {
          console.info('车辆识别结果:' + JSON.stringify(result))
          // 识别完成，隐藏加载动画
          this.isCarIdentifying = false
          
          // 处理车辆识别结果
          if (result.result && result.result.length > 0) {
            this.carIdentifyResults = result.result
            this.carColorResult = result.color_result || ''
            
            // 格式化位置信息
            if (result.location_result) {
              this.carLocationResult = `位置: (${result.location_result.left}, ${result.location_result.top}), 尺寸: ${result.location_result.width}x${result.location_result.height}`
            }
            
            console.info('车辆识别结果列表:' + JSON.stringify(this.carIdentifyResults))
            console.info('车辆颜色:' + this.carColorResult)
            console.info('车辆位置:' + this.carLocationResult)
            
            // 保存扫描文件信息
            this.saveScanFile(result)
          }
        }).catch((err: string) => {
          console.info('车辆识别失败:' + err)
          // 识别失败，隐藏加载动画
          this.isCarIdentifying = false
        })
      }).catch((err: string) => {
        console.info('图像识别token刷新失败:' + err)
        // Token获取失败，隐藏加载动画
        this.isCarIdentifying = false
      })
    }else {
      // 刷新百度token
      this.photoIdentifyService.IDCordIdentifyA().then((token) => {
        console.info('图像识别token:' + token)
        this.globalData.BaiduImgToken = token
        this.imgOcrTypeList.push(this.currentImageRecognitionStyle?.scenes as string)

        this.photoIdentifyService.BaiDuIdentifyA(token, this.globalData.photoBase64, this.imgOcrTypeList).then((result) => {
          console.info('图像识别结果:' + JSON.stringify(result))
          console.info('识别结果数量:' + result.length)
          // 处理结果，确保score统一转换为字符串格式
          this.recognitionResults = result.map((item: BaiDuIdentifyResContentItem): BaiDuIdentifyResContentItem => {
            let scoreStr: string
            if (typeof item.score === 'number') {
              scoreStr = item.score.toString()
            } else if (typeof item.score === 'string') {
              scoreStr = item.score
            } else {
              scoreStr = '0'
            }
            console.info('处理识别项: name=' + item.name + ', score=' + scoreStr)
            return {
              score: scoreStr,
              name: item.name
            } as BaiDuIdentifyResContentItem
          })
          
          console.info('处理后的识别结果数量:' + this.recognitionResults.length)
          console.info('处理后的识别结果:' + JSON.stringify(this.recognitionResults))
          
          // 保存扫描文件信息
          if (this.recognitionResults.length > 0) {
            this.saveScanFile(this.recognitionResults)
          } else {
            console.warn('识别结果为空，无法保存')
          }
        }).catch((err: string) => {
          console.error('图像识别失败:' + err)
        })
      }).catch((err: string) => {
        console.info('图像识别token刷新失败:' + err)
      })
    }

  }

  //页面销毁时全局中的识别结果清空
  aboutToDisappear() {
    this.pixelMapChangeBase64 = ''
  }

  //将选择返回来的uri(只能传一个)通过fs.readSync获取ArrayBuffer
  readUserPhoto2ArrayBuffer(): ArrayBuffer{
    let file = fs.openSync(this.globalData.PrePhotoUri, fs.OpenMode.READ_ONLY)
    let stat = fs.statSync(file.fd)
    let arrayBuffer = new ArrayBuffer(stat.size)
    fs.readSync(file.fd, arrayBuffer)
    fs.closeSync(file)
    return arrayBuffer;
  }


  // 入参为ArrayBuffer，可转换为Uint8Array后再转base64
  arrayBuffer2Base64(arrayBuffer: ArrayBuffer): string {
    return this.uint8Array2Base64(new Uint8Array(arrayBuffer));
  }

  // 入参为Uint8Array
  uint8Array2Base64(uint8Array: Uint8Array): string {
    let base64Helper = new util.Base64Helper();
    return base64Helper.encodeToStringSync(uint8Array);
  }

  // 将score转换为百分比字符串
  formatScore(score: string): string {
    let scoreNum = parseFloat(score)
    if (isNaN(scoreNum)) {
      return '0%'
    }
    return (scoreNum * 100).toFixed(2) + '%'
  }

  // 保存扫描文件信息
  private async saveScanFile(recognitionResult: CarIdentifyResponse | BaiDuIdentifyResContentItem[]) {
    try {
      const now = new Date().toISOString()
      const fileId = `scan_${Date.now()}`
      const fileName = `${this.currentImageRecognitionStyle?.label || '图像识别'}${new Date().toISOString().replace(/[-:T]/g, '').substring(0, 8)}_${Date.now().toString().substring(10)}`
      
      // 保存缩略图
      let thumbnailUri: string | undefined = undefined
      if (this.globalData.photoBase64) {
        const thumbnailPath = await FileOperationsUtils.saveBase64ToFile(this.globalData.photoBase64)
        if (thumbnailPath) {
          const context = getContext() as common.UIAbilityContext
          const FileUtilModule = await import("@pura/harmony-utils")
          const FileUtil = FileUtilModule.FileUtil
          thumbnailUri = FileUtil.getUriFromPath(thumbnailPath)
        }
      }
      
      // 创建文件信息
      const fileInfo: FileInfo = {
        id: fileId,
        name: fileName,
        content: JSON.stringify(recognitionResult),
        createTime: now,
        updateTime: now,
        scanType: 'image_recognition',
        photoBase64: this.globalData.photoBase64,
        recognitionResult: JSON.stringify(recognitionResult),
        imageRecognitionStyle: this.currentImageRecognitionStyle,
        thumbnailUri: thumbnailUri
      }
      
      // 保存到GlobalModel
      this.globalData.addFile(fileInfo)
      console.info('图像识别文件保存成功:', fileId)
    } catch (error) {
      console.error('保存图像识别文件失败:', JSON.stringify(error))
    }
  }

  build() {
    NavDestination(){
      Column(){
        // 导航栏
        Row(){
          Image($r('app.media.back_white'))
            .width(25)
            .height(25)
            .onClick(()=>{
              this.pathStack.pop()
            })

          Text('识别结果')
            .fontSize(18)
            .layoutWeight(1)
            .fontColor(Color.White)
            .textAlign(TextAlign.Center)
            .padding({right: 15})
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)
        .backgroundColor('#416065')
        .padding({top: 55, bottom: 10, left: 20, right: 20})

        Stack(){
          // 原始图片区域（占据下方约40%的空间）
          Column(){
            Image(this.globalData.photoBase64)
              .width('100%')
              .layoutWeight(1)
              .objectFit(ImageFit.Contain)
          }
          .width('100%')
          .layoutWeight(1)
          .padding({bottom: 50})
          .justifyContent(FlexAlign.Center)
          .backgroundColor('#416065')


          // 识别结果列表区域（占据上方约60%的空间）
          Column(){
            if (this.currentImageRecognitionStyle?.label == '车型识别') {
              // 车辆识别结果显示
              if (this.carIdentifyResults.length > 0) {
                Column() {
                  // 车辆颜色和位置信息
                  if (this.carColorResult) {
                    Row() {
                      Text('颜色: ' + this.carColorResult)
                        .fontSize(14)
                        .fontColor('#F5D7B2')
                    }
                    .width('100%')
                    .padding({ left: 20, right: 20, bottom: 10 })
                  }
                  
                  if (this.carLocationResult) {
                    Row() {
                      Text(this.carLocationResult)
                        .fontSize(12)
                        .fontColor('#E0DDCF')
                    }
                    .width('100%')
                    .padding({ left: 20, right: 20, bottom: 10 })
                  }

                  // 车辆识别结果列表
                  List() {
                    ForEach(this.carIdentifyResults, (item: CarIdentifyResult, index: number) => {
                      ListItem() {
                        Row() {
                          // 车辆名称和年份
                          Row() {
                            Text(item.name)
                              .fontSize(14)
                              .fontColor('#333333')
                              .maxLines(1)
                              .textOverflow({ overflow: TextOverflow.Ellipsis })
                            
                            if (item.year) {
                              Text(' (' + item.year + ')')
                                .fontSize(12)
                                .fontColor('#666666')
                                .maxLines(1)
                            }
                          }
                          .backgroundColor('#E0DDCF')
                          .borderRadius(20)
                          .height(36)
                          .padding({ left: 16, right: 16 })
                          .constraintSize({ maxWidth: 300 })
                          .opacity(0.9)

                          // 百分比分数
                          Text((item.score * 100).toFixed(2) + '%')
                            .fontSize(14)
                            .fontColor('#F5D7B2')
                            .margin({ left: 12 })
                            .flexShrink(0)

                          // 小圆形指示器
                          Column()
                            .width(10)
                            .height(10)
                            .backgroundColor('#F5D7B2')
                            .borderRadius(4)
                            .margin({ left: 12 })
                            .flexShrink(0)
                        }
                        .width('100%')
                        .padding({ top: 8, bottom: 8, left: 20, right: 20 })
                        .justifyContent(FlexAlign.End)
                        .alignItems(VerticalAlign.Center)
                      }
                    })
                  }
                  .width('100%')
                  .layoutWeight(1)
                  .padding({ top: 10 })
                }
                .width('100%')
                .layoutWeight(1)
              } else if (this.isCarIdentifying) {
                // 车辆识别加载中
                Column(){
                  Column() {
                    LoadingProgress()
                      .width(50)
                      .height(50)
                      .color(Color.White)

                    Text('识别中...')
                      .fontSize(16)
                      .fontColor(Color.White)
                      .margin({ top: 16 })
                  }
                  .padding({left: 20, right: 20, top: 15, bottom: 15})
                  .width('35%')
                  .justifyContent(FlexAlign.Center)
                  .alignItems(HorizontalAlign.Center)
                  .backgroundColor(Color.Black)
                  .borderRadius(10)
                }
                .width('100%')
                .height('100%')
                .backgroundColor('rgba(60, 63, 65, 0.6)')
                .justifyContent(FlexAlign.Center)
              }
            } else if (this.recognitionResults.length > 0) {
              // 其他识别结果显示
              List() {
                ForEach(this.recognitionResults, (item: BaiDuIdentifyResContentItem, index: number) => {
                  ListItem() {
                    Row() {
                      // 识别名称按钮（椭圆形）- 使用自定义样式实现
                      Row() {
                        Text(item.name)
                          .fontSize(14)
                          .fontColor('#333333')
                          .maxLines(1)
                          .textOverflow({ overflow: TextOverflow.Ellipsis })
                      }
                      .backgroundColor('#E0DDCF')
                      .borderRadius(20)
                      .height(36)
                      .padding({ left: 16, right: 16 })
                      .constraintSize({ maxWidth: 200 })
                      .opacity(0.9)

                      // 百分比分数
                      Text(this.formatScore(item.score as  string))
                        .fontSize(14)
                        .fontColor('#F5D7B2')
                        .margin({ left: 12 })
                        .flexShrink(0)

                      // 小圆形指示器
                      Column()
                        .width(10)
                        .height(10)
                        .backgroundColor('#F5D7B2')
                        .borderRadius(4)
                        .margin({ left: 12 })
                        .flexShrink(0)
                    }
                    .width('100%')
                    .padding({ top: 8, bottom: 8, left: 20, right: 20 })
                    .justifyContent(FlexAlign.End)
                    .alignItems(VerticalAlign.Center)
                  }
                })
              }
              .width('100%')
              .layoutWeight(1)
              .padding({ top: 10 })
            } else {
              // 加载中或暂无结果
              // Column() {
              //   Text('识别中...')
              //     .fontSize(14)
              //     .fontColor(Color.White)
              // }
              // .width('100%')
              // .layoutWeight(1)
              // .justifyContent(FlexAlign.Center)
              Column(){
                Column() {
                  LoadingProgress()
                    .width(50)
                    .height(50)
                    .color(Color.White)

                  Text('识别中...')
                    .fontSize(16)
                    .fontColor(Color.White)
                    .margin({ top: 16 })
                }
                .padding({left: 20, right: 20, top: 15, bottom: 15})
                .width('35%')
                .justifyContent(FlexAlign.Center)
                .alignItems(HorizontalAlign.Center)
                .backgroundColor(Color.Black)
                .borderRadius(10)
              }
              .width('100%')
              .height('100%')
              .backgroundColor('rgba(60, 63, 65, 0.6)')
              .justifyContent(FlexAlign.Center)
            }
          }
          .width('100%')
          .layoutWeight(3)  // 60% 的空间比例
          .opacity(0.9)
        }
        .width('100%')
        .layoutWeight(1)  // 40% 的空间比例

      }
      .width('100%')
      .height('100%')
      .backgroundColor('#416065')
    }
    .onReady((context: NavDestinationContext) => {
      this.pathStack = context.pathStack;
    })
    // 隐藏导航栏
    .hideBackButton(true)
  }
}