import {
  PhotoPickerComponent,
  PickerController,
  PickerOptions,
  DataType,
  BaseItemInfo,
  ItemInfo,
  PhotoBrowserInfo,
  ItemType,
  ClickType,
  MaxCountType,
  PhotoBrowserRange,
  ReminderMode,
} from '@ohos.file.PhotoPickerComponent';
import photoAccessHelper from '@ohos.file.photoAccessHelper';
import { AppStorageV2, promptAction } from '@kit.ArkUI';
import { util } from '@kit.ArkTS';
import { fileIo as fs } from '@kit.CoreFileKit';
import GlobalModel from '../../model/GlobalModel';
import { ImageTitleBean,  } from '../../bean/TypeBean';
import { Toast } from '../../utils/Toast';
import { PreferencesUtil } from '@pura/harmony-utils';

@Builder
export function SelectPhotoBuilder() {
  SelectPhoto()
}

@Component
export default struct SelectPhoto {

  // 组件初始化时设置参数信息
  pickerOptions: PickerOptions = new PickerOptions();

  // 组件初始化完成后，可控制组件部分行为
  @State pickerController: PickerController = new PickerController();

  //目前选择的图片
  @State currentUri: string = '';

  //是否显示大图
  @State isBrowserShow: boolean = false;
  @StorageLink('FunctionAreaName') functionAreaName : string = ''   // 功能区域名称
  @StorageLink('FunctionName') functionName : string = ''   // 功能名称
  @StorageLink('CurrentCertificateRecognitionStyle') currentCertificateRecognitionStyle: ImageTitleBean | undefined = undefined;   // 当前选中的证件样式

  globalData: GlobalModel = AppStorageV2.connect(GlobalModel,'globalModel',() => new GlobalModel())!
  pathStack : NavPathStack = AppStorageV2.connect(NavPathStack,'navStack',() => new NavPathStack())!

  aboutToAppear() {
    // 设置picker宫格页数据类型
    this.pickerOptions.MIMEType = photoAccessHelper.PhotoViewMIMETypes.IMAGE_VIDEO_TYPE // 图片和照片都显示;
    // 最大选择数量
    // 检查是否是身份证扫描
    if(this.functionAreaName == '证件扫描' && this.currentCertificateRecognitionStyle?.label == '身份证'){
      // 身份证扫描需要选择两张照片
      this.pickerOptions.maxSelectNumber = 2;
    }else if(this.globalData.enterAlbumType == 0){
      this.pickerOptions.maxSelectNumber = 1;
    }else {
      this.pickerOptions.maxSelectNumber = 3;
    }
    // 超出最大选择数量时
    this.pickerOptions.maxSelectedReminderMode = ReminderMode.TOAST;
    // 是否展示搜索框，默认false
    this.pickerOptions.isSearchSupported = false;
    // 是否支持拍照，默认false
    this.pickerOptions.isPhotoTakingSupported = false;

    // 每次进入都重新开始选择
    this.globalData.selectedImageUris = [];
    this.pickerOptions.preselectedUris = [];
    // 清空身份证照片数组
    this.globalData.idCardPhotos = [];
  }

  //页面显示时调用，用于同步选择状态
  onPageShow() {
    // 每次进入都重新开始选择
    this.globalData.selectedImageUris = [];
    this.pickerOptions.preselectedUris = [];
  }

  //页面销毁时，可释放资源
  aboutToDisappear() {
  }

  //将URI转换为ArrayBuffer
  readUri2ArrayBuffer(uri: string): ArrayBuffer{
    let file = fs.openSync(uri, fs.OpenMode.READ_ONLY)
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

  // 资源被选中回调，返回资源的信息，以及选中方式
  private onItemClicked(itemInfo: ItemInfo, clickType: ClickType): boolean {
    if (!itemInfo) {
      return false;
    }
    let type: ItemType | undefined = itemInfo.itemType;
    let uri: string | undefined = itemInfo.uri;
    if (type === ItemType.CAMERA) {
      // 点击相机item
      return true; // 返回true则拉起系统相机，若应用需要自行处理则返回false。
    } else {
      if (clickType === ClickType.SELECTED) {
        // 应用做自己的业务处理
        if (uri) {
          // 添加到当前选择列表
          this.globalData.selectedImageUris.push(uri);
          this.pickerOptions.preselectedUris = [...this.globalData.selectedImageUris];
        }
        return true; // 返回true则勾选，否则则不响应勾选。
      } else if (clickType === ClickType.DESELECTED){
        if (uri) {
          // 从当前选择列表中移除
          this.globalData.selectedImageUris = this.globalData.selectedImageUris.filter((item: string) => {
            return item != uri;
          });
          this.pickerOptions.preselectedUris = [...this.globalData.selectedImageUris];
        }
      }
      return true;
    }
  }

  build() {
    NavDestination() {
      Column() {
        //这里模拟应用顶部的返回,取消和相册分类的效果
        Row(){
          Image($r('app.media.back_white'))
            .width(15)
            .height(15)
            .fillColor('#ffffff')
            .onClick(()=>{
              this.pathStack.pop()
            })

          Text('相机胶卷')
            .fontSize(18)
            .fontColor('#ffffff')

          Text('取消')
            .fontSize(15)
            .fontColor('#ffffff')
            .onClick(()=>{
              this.pathStack.pop()
            })
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)
        .backgroundColor('#393a3e')
        .padding({top: 60, bottom: 15, left: 20, right: 20})

        PhotoPickerComponent({
          pickerOptions: this.pickerOptions,
          onItemClicked: (itemInfo: ItemInfo, clickType: ClickType): boolean => this.onItemClicked(itemInfo, clickType),
          pickerController: this.pickerController,
        })
          .margin(2)
          .layoutWeight(1)

        // 这里模拟应用侧底部的选择栏
        Row() {
          // 进入大图，预览已选择的图片
          Text('预览')
            .fontSize(15)
            .fontColor(this.globalData.selectedImageUris.length == 0 ? '#ffffff' : '#f76230')
            .onClick(() => {
              if (this.globalData.selectedImageUris.length > 0) {
                // 后续进行预览
                this.pathStack.pushPathByName('PhotoPreview', null, false);
              }
            })

          Text(this.globalData.selectedImageUris.length == 0 ? '请选择' : `${this.globalData.selectedImageUris.length}已完成`)
            .fontSize(15)
            .fontColor(this.globalData.selectedImageUris.length == 0 ? '#ffffff' : '#f76230')
            .onClick(() => {
              console.info('this.globalData.selectedImageUris' + this.globalData.selectedImageUris)
              if(this.globalData.selectedImageUris.length > 0){
                // 检查是否是身份证扫描
                if(this.currentCertificateRecognitionStyle?.label == '身份证'){
                  // 身份证扫描需要选择两张照片
                  if(this.globalData.selectedImageUris.length < 2){
                    // 只选择了一张照片，提示用户
                    promptAction.showToast({ message: '请选择正反两面', duration: 2000 });
                    return;
                  }
                  // 选择了两张照片，转换为base64并存储
                  let photo1Base64 = 'data:image/jpeg;base64,' + this.arrayBuffer2Base64(this.readUri2ArrayBuffer(this.globalData.selectedImageUris[0]));
                  let photo2Base64 = 'data:image/jpeg;base64,' + this.arrayBuffer2Base64(this.readUri2ArrayBuffer(this.globalData.selectedImageUris[1]));
                  this.globalData.idCardPhotos = [photo1Base64, photo2Base64];
                  // 跳转到裁剪页面
                  this.pathStack.replacePathByName('Cutting', null, false);
                }else {
                  // 将当前选择的图片添加到图片识别列表
                  this.globalData.PrePhotoUri = this.globalData.selectedImageUris[0]

                  if(this.functionAreaName == '文件处理'){
                    if(this.functionName == '拍图识字'){
                      // 用图库选择的方式跳转到预览页面
                      this.pathStack.pushPathByName('PreScan', null, false);
                    }else if(this.functionName == '拍照扫描'){
                      // 用图库选择的方式跳转到裁剪页面
                      this.pathStack.pushPathByName('Cutting', null, false);
                    }
                  }else if(this.functionAreaName == '图像识别'){
                      // 图像识别结果页面
                      this.pathStack.pushPathByName('ImageRecognitionResult', null, false);
                  }else if(this.functionAreaName == '证件扫描'){
                    // 图像识别结果页面
                    this.pathStack.pushPathByName('Cutting', null, false);
                  }else if(this.functionName == 'AI智能抠图'){
                    // 用图库选择的方式跳转到AI智能抠图页面
                    this.globalData.isFromGallery = true;
                    this.pathStack.pushPathByName('CutoutPreview', null, false);
                  }
                }
              }
            })
        }
        .width('100%')
        .padding(20)
        .justifyContent(FlexAlign.SpaceBetween)
        .backgroundColor('#393a3e')
      }
      .width('100%')
      .height("100%")
    }
    .onReady((context: NavDestinationContext) => {
      this.pathStack = context.pathStack;
    })
    .hideBackButton(true)
  }
}