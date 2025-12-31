import { camera } from '@kit.CameraKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { image } from '@kit.ImageKit';
import { photoAccessHelper } from '@kit.MediaLibraryKit';
import { abilityAccessCtrl, PermissionRequestResult, Permissions } from '@kit.AbilityKit';
import { AppStorageV2, promptAction } from '@kit.ArkUI';
import { fileIo } from '@kit.CoreFileKit';
import { util } from '@kit.ArkTS';
import GlobalModel from '../../model/GlobalModel';
import {  imageRecognitionAreaArray } from '../../model/HomeModel';
import { ImageTitleBean,  } from '../../bean/TypeBean';
import { PreferencesUtil } from '@pura/harmony-utils';
import { Toast } from '../../utils/Toast';

@Builder
export function CameraMainABuilder() {
  CameraMainA()
}

@Component
export default struct CameraMainA {
  context: Context = getContext(this) as Context;
  @State pixelMap: image.PixelMap | undefined = undefined;
  @State finalPixelMap: image.PixelMap | undefined = undefined;
  @State buffer: ArrayBuffer | undefined = undefined;
  @State surfaceId: string = '';
  @State hasPicture: boolean = false;
  @State fileNames: string[] = [];
  @State imageSize: image.Size = { width: 1920, height: 1080 };
  @State saveButtonOptions: SaveButtonOptions = {
    icon: SaveIconStyle.FULL_FILLED,
    text: SaveDescription.SAVE_IMAGE,
    buttonType: ButtonType.Capsule
  }
  @State isTorchOn: boolean = false; // 添加手电筒状态
  @State ca :Number  = 0

  @State cameraStyleShow: boolean = false;  // 拍照框显示
  @StorageLink('IdCardPhotoCount') idCardPhotoCount: number = 0;  // 身份证拍照次数（0=未拍照，1=已拍正面，2=已拍背面）
  @State firstPhotoBase64: string = '';  // 存储第一张照片（身份证正面）的base64
  @StorageLink('FunctionAreaName') functionAreaName : string = ''   // 功能区域名称
  @StorageLink('FunctionName') functionName : string = ''   // 功能名称
  @StorageLink('CurrentImageRecognitionStyle') currentImageRecognitionStyle: ImageTitleBean | undefined = undefined;   // 当前选中的图像样式
  private mXComponentController: XComponentController = new XComponentController;
  private cameraManager: camera.CameraManager | undefined = undefined;
  private cameraSession: camera.PhotoSession | undefined = undefined;
  private photoOutput: camera.PhotoOutput | undefined = undefined;
  private cameraInput: camera.CameraInput | undefined = undefined;
  private previewOutput: camera.PreviewOutput | undefined = undefined;
  private imageReceiver: image.ImageReceiver | undefined = undefined;

  pathStack : NavPathStack = AppStorageV2.connect(NavPathStack,'navStack',() => new NavPathStack())!
  globalData: GlobalModel = AppStorageV2.connect(GlobalModel,'globalModel',() => new GlobalModel())!

  aboutToAppear(): void {
    let permissions: Array<Permissions> = [
      'ohos.permission.CAMERA',
      'ohos.permission.WRITE_MEDIA',
      'ohos.permission.READ_MEDIA',
      'ohos.permission.MEDIA_LOCATION',
    ];
    let atManager: abilityAccessCtrl.AtManager = abilityAccessCtrl.createAtManager();
    // requestPermissionsFromUser会判断权限的授权状态来决定是否唤起弹窗
    atManager.requestPermissionsFromUser(this.context, permissions).then((data: PermissionRequestResult) => {
      let grantStatus: Array<number> = data.authResults;
      let length: number = grantStatus.length;
      for (let i = 0; i < length; i++) {
        if (grantStatus[i] != 0) {
          // 用户拒绝授权，提示用户必须授权才能访问当前页面的功能，并引导用户到系统设置中打开相应的权限
          return;
        }
      }
      console.info(`Success to request permissions from user. authResults is ${grantStatus}.`);
    }).catch((err: BusinessError) => {
      console.error(`Failed to request permissions from user. Code is ${err.code}, message is ${err.message}`);
    })
  }

  // 页面销毁时,释放资源
  aboutToDisappear(): void {
    this.releaseCamera();
    // 重置身份证拍照状态
    this.idCardPhotoCount = 0;
    this.firstPhotoBase64 = '';
    this.globalData.idCardPhotos = [];
    this.currentImageRecognitionStyle = undefined;
    this.functionAreaName = '';
    this.functionName = '';
  }

  createCameraManager() {
    // 创建CameraManager对象
    let cameraManager: camera.CameraManager = camera.getCameraManager(this.context);
    if (!cameraManager) {
      console.error('CameraDemo camera.getCameraManager error');
      return;
    }
    this.cameraManager = cameraManager;
    // 监听相机状态变化
    this.cameraManager.on('cameraStatus', (err: BusinessError, cameraStatusInfo: camera.CameraStatusInfo) => {
      console.info(`CameraDemo camera: ${cameraStatusInfo.camera.cameraId}, status: ${cameraStatusInfo.status}`);
    });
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

  //PixelMap通过ImagePacker组件packToData获取ArrayBuffer
  async readPixelMap2ArrayBuffer(pixelMap: image.PixelMap | undefined, packOpts: image.PackingOption): Promise<ArrayBuffer>{
    try {
      let imagePackerApi: image.ImagePacker = image.createImagePacker();
      return await imagePackerApi.packToData(pixelMap, packOpts);
    } catch (e) {
      console.error(`Failed to pack the image.code ${e.code},message is ${e.message}`);
    }
    return new ArrayBuffer(0);
  }

  @Builder
  imageBuilder(img:  ResourceStr){
    Image(img)
      .width('80%')
      .objectFit(ImageFit.Contain)
  }

  build() {
    NavDestination() {
      Column() {
        // 导航栏
        if(this.functionAreaName == '文件处理'){
          Row(){
            Image($r('app.media.back_white'))
              .width(25)
              .height(25)
              .onClick(()=>{
                this.pathStack.pop()
              })

            Text(this.functionName)
              .fontSize(18)
              .layoutWeight(1)
              .fontColor(Color.White)
              .textAlign(TextAlign.Center)
              .padding({right: 15})
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceBetween)
          .backgroundColor('#416065')
          .padding({top: 55, bottom: 15, left: 20, right: 20})
        }else if(this.functionAreaName == '图像识别' ){
          Row(){
            Image($r('app.media.back_white'))
              .height(35)
              .height(35)
              .onClick(()=>{
                this.pathStack.pop()
              })

            // Image($r('app.media.camera_filter_on'))
            //   .height(35)
            //   .height(35)
            //   .objectFit(ImageFit.Contain)
            //   .margin({left: 200})
            //   .onClick(()=>{
            //     // 滤镜
            //
            //   })

            Image(this.isTorchOn ? $r('app.media.camera_flash_close') : $r('app.media.camera_flash_open'))
              .height(35)
              .height(35)
              .objectFit(ImageFit.Contain)
              .onClick(()=>{
                // 闪光灯
                this.toggleTorch();
              })
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceBetween)
          .backgroundColor('#416065')
          .padding({top: 55, bottom: 15, left: 20, right: 20})
        }


        Stack({alignContent: Alignment.Bottom}){
          XComponent({
            id: '',
            type: 'surface',
            libraryname: '',
            controller: this.mXComponentController
          })
            .onLoad(() =>{
              // 设置Surface宽高（1920*1080），预览尺寸设置参考前面 previewProfilesArray 获取的当前设备所支持的预览分辨率大小去设置
              // 预览流与录像输出流的分辨率的宽高比要保持一致
              this.mXComponentController.setXComponentSurfaceSize({ surfaceWidth: 1920, surfaceHeight: 1080 });
              // 获取Surface ID
              this.surfaceId = this.mXComponentController.getXComponentSurfaceId();
              setTimeout(async () => {
                await this.prepareCamera(this.ca);
              }, 500);
            })
            .width('100%')
            .layoutWeight(1)

          // 图像识别样式选择
          if(this.functionAreaName == '图像识别'){
            List(){
              ForEach(imageRecognitionAreaArray, (item: ImageTitleBean, index: number ) => {
                ListItem(){
                  Column({space: 5}){
                    Image(item.icon)
                      .width(50)
                      .height(50)
                      .border({color: this.currentImageRecognitionStyle?.id === item.id ? '#F5D7B2' : '', width: this.currentImageRecognitionStyle?.id === item.id ? 1 : 0})

                    Text(item.label)
                      .fontSize(12)
                      .fontColor('#F5D7B2')
                      .textAlign(TextAlign.Center)
                  }
                  .margin({left: 15, right: 15})
                  .onClick(() => {
                    this.currentImageRecognitionStyle = item;
                  })
                }
              })
            }
            .width('100%')
            .height(75)
            .alignListItem(ListItemAlign.Center)
            .listDirection(Axis.Horizontal) // 横向
            .scrollBar(BarState.Off)
          }
        }
        .width('100%')
        .layoutWeight(1)

        Row(){
          Column({space: 10}){
            Image($r('app.media.camera_album'))
              .width(40)
              .objectFit(ImageFit.Contain)

            Text('相册')
              .fontSize(14)
              .fontColor('#F5D7B2')
          }
          .onClick(() => {
            // 标志从哪里进入图库
            this.globalData.enterAlbumType = 0;
            // 设置全局变量，标志不是图库选择进入识别
            this.globalData.isFromGallery = true;
            // 打开相册
            this.pathStack.pushPathByName('SelectPhoto', null, false);
          })


          Column({space: 10}){
            Image($r('app.media.camera_shoot'))
              .width(55)
              .objectFit(ImageFit.Contain)

            Text('拍摄')
              .fontSize(14)
              .fontColor('#F5D7B2')
          }
          .margin({left: 100})
          .onClick(async () => {
            this.globalData.isFromGallery = false;  // 标志不是图库选择进入识别
            let photoCaptureSetting: camera.PhotoCaptureSetting = {
              quality: camera.QualityLevel.QUALITY_LEVEL_HIGH, // 设置图片质量高
              rotation: camera.ImageRotation.ROTATION_0 // 设置图片旋转角度0
            }
            // 1、通过拍照流实现：点击拍照
            await this.photoOutput?.capture(photoCaptureSetting).catch((error: BusinessError) => {
              console.error(`CameraDemo Failed to capture the photo ${error.message}`); //不符合条件则进入
            })

          })

        }
        .padding({top: 20, bottom: 20, left: 30, right: 30})
        .width('100%')
        .backgroundColor('#416065')
        .justifyContent(FlexAlign.Start)
      }
      .width('100%')
      .height('100%')
    }
    .onReady((context: NavDestinationContext) => {
      this.pathStack = context.pathStack;
    })
    .hideBackButton(true)
  }


  async prepareCamera(ca:Number) {
    this.releaseCamera()
    this.createCameraManager();

    if (!this.cameraManager) {
      console.error('CameraDemo cameraManager is undefined.')
      return;
    }

    // 获取支持指定的相机设备对象
    let cameraDevices: Array<camera.CameraDevice> = [];
    let CameraDevice:camera.CameraDevice
    try {
      cameraDevices = this.cameraManager.getSupportedCameras();
    } catch (error) {
      let err = error as BusinessError;
      console.error(`CameraDemo The getSupportedCameras call failed. error: ${JSON.stringify(err)}`)
    }

    cameraDevices.forEach((cameraDevice: camera.CameraDevice) => {
      console.info(`CameraDemo cameraId: ${cameraDevice.cameraId}, cameraPosition: ${cameraDevice.cameraPosition.toString()}, cameraType: ${cameraDevice.cameraType.toString()}, connectionType: ${cameraDevice.connectionType.toString()}`)
    })

    // 创建相机输入流

    try {
      if (ca==0) {
        CameraDevice = cameraDevices[0]
      }else {
        CameraDevice = cameraDevices[1]
      }
      this.cameraInput = this.cameraManager.createCameraInput(CameraDevice);

    } catch (error) {
      let err = error as BusinessError;
      console.error(`CameraDemo createCaptureSession error. error: ${JSON.stringify(err)}`);
      return
    }
    // 监听cameraInput错误信息
    this.cameraInput.on('error', CameraDevice, (error: BusinessError) => {
      console.error(`CameraDemo Camera input error: ${JSON.stringify(error)}`);
    });

    // 打开相机
    try {
      await this.cameraInput.open();
    } catch (error) {
      let err = error as BusinessError;
      console.error(`CameraDemo cameraInput open error. error: ${JSON.stringify(err)}`);
    }

    // 获取指定的相机设备对象支持的模式
    let cameraSceneModes: Array<camera.SceneMode> = [];
    try {
      cameraSceneModes = this.cameraManager.getSupportedSceneModes(cameraDevices[0]);
      cameraSceneModes.forEach((cameraSceneMode: camera.SceneMode) => {
        console.info(`CameraDemo cameraSceneMode: ${cameraSceneMode.toString()}`)
      })
    } catch (error) {
      let err = error as BusinessError;
      console.error(`CameraDemo The getSupportedSceneModes call failed. error: ${JSON.stringify(err)}`)
    }

    // 获取相机设备支持的输出流能力
    let cameraOutputCapability: camera.CameraOutputCapability = this.cameraManager.getSupportedOutputCapability(CameraDevice, camera.SceneMode.NORMAL_PHOTO)
    if (!cameraOutputCapability) {
      console.error('CameraDemo cameraManager.getSupportedOutputCapability error');
      return;
    }
    this.printCameraOutputCapability(cameraOutputCapability);
    let previewProfile = cameraOutputCapability.previewProfiles[0];
    cameraOutputCapability.previewProfiles.forEach((profile) => {
      if (profile.size.width == this.imageSize.width && profile.size.height == this.imageSize.height) {
        previewProfile = profile;
        return;
      }
    })
    this.imageSize = previewProfile.size;

    // 创建相机预览输出流
    try {
      this.previewOutput = this.cameraManager.createPreviewOutput(previewProfile, this.surfaceId);
    } catch (error) {
      let err = error as BusinessError;
      console.error(`CameraDemo createCaptureSession error. error: ${JSON.stringify(err)}`);
      return
    }
    // 监听previewOutput错误信息
    this.previewOutput.on('error', (error: BusinessError) => {
      console.error(`CameraDemo previewOutput error: ${JSON.stringify(error)}`);
    });

    //双路预览: 创建 预览流2 输出对象
    try {
      this.imageReceiver = image.createImageReceiver(this.imageSize, image.ImageFormat.JPEG, 8);

      this.onImageArrival(this.imageReceiver);
    } catch (error) {
      let err = error as BusinessError;
      console.error(`CameraDemo createImageReceiver error ${JSON.stringify(err)}`);
      return
    }

    // 创建拍照输出流
    try {
      let photoProfile = cameraOutputCapability.photoProfiles[0];
      cameraOutputCapability.photoProfiles.forEach((profile) => {
        if (profile.size.width == this.imageSize.width && profile.size.height == this.imageSize.height) {
          photoProfile = profile;
          return;
        }
      })
      this.photoOutput = this.cameraManager.createPhotoOutput(photoProfile);
    } catch (error) {
      let err = error as BusinessError;
      console.error(`CameraDemo createPhotoOutput error ${JSON.stringify(err)}`);
    }
    if (this.photoOutput === undefined) {
      console.error('CameraDemo photoOutput is undefined.');
      return;
    }

    //调用上面的回调函数来保存图片
    this.setPhotoOutputCb(this.photoOutput);

    // 创建相机会话
    try {
      // this.cameraSession = this.cameraManager.createCaptureSession();
      this.cameraSession = this.cameraManager.createSession<camera.PhotoSession>(camera.SceneMode.NORMAL_PHOTO);
    } catch (error) {
      let err = error as BusinessError;
      console.error(`CameraDemo createCaptureSession error. error: ${JSON.stringify(err)}`);
      return
    }
    // 监听session错误信息
    this.cameraSession.on('error', (error: BusinessError) => {
      console.error(`CameraDemo Capture session error: ${JSON.stringify(error)}`);
    });

    // 开始会话配置
    try {
      this.cameraSession.beginConfig()
    } catch (error) {
      let err = error as BusinessError;
      console.error(`CameraDemo beginConfig error. error: ${JSON.stringify(err)}`);
    }

    // 向会话中添加相机输入流
    try {
      this.cameraSession.addInput(this.cameraInput)
    } catch (error) {
      let err = error as BusinessError;
      console.error(`CameraDemo addInput error. error: ${JSON.stringify(err)}`);
    }

    // 向会话中添加预览输出流
    try {
      this.cameraSession.addOutput(this.previewOutput)
    } catch (error) {
      let err = error as BusinessError;
      console.error(`CameraDemo add previewOutput error. error: ${JSON.stringify(err)}`);
    }

    // 向会话中添加拍照输出流
    try {
      this.cameraSession.addOutput(this.photoOutput);
    } catch (error) {
      let err = error as BusinessError;
      console.error(`CameraDemo add photoOutput error. error: ${JSON.stringify(err)}`);
    }

    // 提交会话配置
    try {
      await this.cameraSession.commitConfig();
    } catch (error) {
      let err = error as BusinessError;
      console.error(`CameraDemo captureSession commitConfig error: ${JSON.stringify(err)}`);
    }

    // 启动会话
    try {
      await this.cameraSession.start();
    } catch (error) {
      let err = error as BusinessError;
      console.error(`CameraDemo captureSession start error: ${JSON.stringify(err)}`);
    }

    // 配置相机的参数可以调整拍照的一些功能，包括闪光灯、变焦、焦距等。
    this.configuringSession(this.cameraSession)
  }

  configuringSession(photoSession: camera.PhotoSession): void {
    // 判断设备是否支持闪光灯
    let flashStatus: boolean = false;
    try {
      flashStatus = photoSession.hasFlash();
    } catch (error) {
      let err = error as BusinessError;
      console.error(`CameraDemo Failed to hasFlash. error: ${JSON.stringify(err)}`);
    }
    console.info(`CameraDemo Returned with the flash light support status: ${flashStatus}`);
    if (flashStatus) {
      // 判断是否支持自动闪光灯模式
      let flashModeStatus: boolean = false;
      try {
        let status: boolean = photoSession.isFlashModeSupported(camera.FlashMode.FLASH_MODE_AUTO);
        flashModeStatus = status;
      } catch (error) {
        let err = error as BusinessError;
        console.error(`CameraDemo Failed to check whether the flash mode is supported. error: ${JSON.stringify(err)}`);
      }
      if (flashModeStatus) {
        // 设置自动闪光灯模式
        try {
          photoSession.setFlashMode(camera.FlashMode.FLASH_MODE_AUTO);
        } catch (error) {
          let err = error as BusinessError;
          console.error(`CameraDemo Failed to set the flash mode. error: ${JSON.stringify(err)}`);
        }
      }
    }
    // 判断是否支持连续自动变焦模式
    let focusModeStatus: boolean = false;
    try {
      let status: boolean = photoSession.isFocusModeSupported(camera.FocusMode.FOCUS_MODE_CONTINUOUS_AUTO);
      focusModeStatus = status;
    } catch (error) {
      let err = error as BusinessError;
      console.error(`CameraDemo Failed to check whether the focus mode is supported. error: ${JSON.stringify(err)}`);
    }
    if (focusModeStatus) {
      // 设置连续自动变焦模式
      try {
        photoSession.setFocusMode(camera.FocusMode.FOCUS_MODE_CONTINUOUS_AUTO);
      } catch (error) {
        let err = error as BusinessError;
        console.error(`CameraDemo Failed to set the focus mode. error: ${JSON.stringify(err)}`);
      }
    }
    // 获取相机支持的可变焦距比范围
    let zoomRatioRange: Array<number> = [];
    try {
      zoomRatioRange = photoSession.getZoomRatioRange();
    } catch (error) {
      let err = error as BusinessError;
      console.error(`CameraDemo Failed to get the zoom ratio range. error: ${JSON.stringify(err)}`);
    }
    if (zoomRatioRange.length <= 0) {
      return;
    }
    // 设置可变焦距比
    try {
      photoSession.setZoomRatio(zoomRatioRange[0]);
    } catch (error) {
      let err = error as BusinessError;
      console.error(`CameraDemo Failed to set the zoom ratio value. error: ${JSON.stringify(err)}`);
    }
  }

  // 添加切换手电筒的方法
  toggleTorch(): void {
    if (!this.cameraSession) {
      console.error('CameraDemo cameraSession is undefined.');
      return;
    }

    try {
      // 检查是否支持闪光灯
      if (this.cameraSession.hasFlash()) {
        // 切换手电筒状态
        this.isTorchOn = !this.isTorchOn;

        // 设置闪光灯模式为常开或关闭
        if (this.isTorchOn) {
          this.cameraSession.setFlashMode(camera.FlashMode.FLASH_MODE_ALWAYS_OPEN);
          console.info('CameraDemo Torch turned ON');
        } else {
          // 尝试使用 FLASH_MODE_AUTO 关闭手电筒
          this.cameraSession.setFlashMode(camera.FlashMode.FLASH_MODE_AUTO);
          console.info('CameraDemo Torch turned OFF');
        }
      } else {
        console.warn('CameraDemo Flash is not supported');
        promptAction.showToast({ message: '设备不支持手电筒功能' });
      }
    } catch (error) {
      let err = error as BusinessError;
      console.error(`CameraDemo Failed to toggle torch. error: ${JSON.stringify(err)}`);
      promptAction.showToast({ message: '切换手电筒失败' });
    }
  }

  // 通过Surface进行数据传递，通过ImageReceiver的surface获取预览图像。
  async onImageArrival(receiver: image.ImageReceiver): Promise<void> {
    receiver.on('imageArrival', () => {
      receiver.readNextImage(async (err, nextImage: image.Image) => {
        console.info(`enter CameraDemo imageArrival, nextImage: ${JSON.stringify(nextImage)}`)
        if (err || nextImage === undefined) {
          console.error(`CameraDemo imageArrival error, error is ${JSON.stringify(err)} or nextImage is undefined`)
          return;
        }
        nextImage.getComponent(image.ComponentType.JPEG, async (err, imgComponent: image.Component) => {
          if (err || imgComponent === undefined) {
            console.error(`CameraDemo getComponent error, error is ${JSON.stringify(err)} or imgComponent is undefined`)
            return;
          }
          if (imgComponent.byteBuffer as ArrayBuffer) {
            let sourceOptions: image.SourceOptions = {
              sourceDensity: 0,
              sourcePixelFormat: image.PixelMapFormat.NV21, // NV21
              sourceSize: this.imageSize
            }
            let imageSource: image.ImageSource = image.createImageSource(imgComponent.byteBuffer, sourceOptions);
            let opts: image.InitializationOptions = {
              editable: false,
              pixelFormat: image.PixelMapFormat.NV21,
              size: this.imageSize
            }
            let pixelMap = await imageSource.createPixelMap(opts);
            await pixelMap.rotate(90.0);
            this.pixelMap = pixelMap;
            await imageSource.release();
          } else {
            return;
          }
          nextImage.release()
        })
      })
    })
  }

  setPhotoOutputCb(photoOutput: camera.PhotoOutput) {
    //设置回调之后，调用photoOutput的capture方法，就会将拍照的buffer回传到回调中
    photoOutput.on('photoAvailable', (errCode: BusinessError, photo: camera.Photo): void => {
      console.info(`CameraDemo getPhoto start. err: ${JSON.stringify(errCode)}`);
      if (errCode || photo === undefined || photo.main === undefined) {
        console.error('CameraDemo getPhoto failed');
        return;
      }
      let imageObj = photo.main;
      imageObj.getComponent(image.ComponentType.JPEG, async (errCode: BusinessError, component: image.Component): Promise<void> => {
        console.info('CameraDemo getComponent start');
        if (errCode || component === undefined) {
          console.error('CameraDemo getComponent failed');
          return;
        }
        let buffer: ArrayBuffer;
        if (component.byteBuffer) {
          buffer = component.byteBuffer;
          this.buffer = buffer;
          let sourceOptions: image.SourceOptions = {
            sourceDensity: 0, // 在不确定当前密度时传0
            sourcePixelFormat: image.PixelMapFormat.RGBA_8888,
            sourceSize: this.imageSize
          }
          let imageSource: image.ImageSource = image.createImageSource(buffer, sourceOptions);
          let opts: image.InitializationOptions = {
            editable: false,
            pixelFormat: image.PixelMapFormat.RGBA_8888,
            size: this.imageSize
          }
          let pixelMap = await imageSource.createPixelMap(opts);
          this.finalPixelMap = pixelMap;
          console.info('this.finalPixelMap111' + this.finalPixelMap)

          // 将拍照得到的finalPixelMap转为base64
          this.readPixelMap2ArrayBuffer(this.finalPixelMap, {format: 'image/jpeg', quality: 100}).then((arrayBuffer) => {
            let pixelMapChangeBase64 = 'data:image/jpeg;base64,' + this.arrayBuffer2Base64(arrayBuffer)
            console.info('this.photoBase64结果:' + pixelMapChangeBase64)
            AppStorage.setOrCreate('PixelMapChangeBase64',pixelMapChangeBase64)

            if(this.functionAreaName == '文件处理'){
              if(this.functionName == '拍图识字'){
                // 用相机拍照的方式跳转到预览页面
                this.pathStack.pushPathByName('PreScan', null, false);
              }else if(this.functionName == '拍照扫描'){
                // 用相机拍照的方式跳转到裁剪页面
                this.pathStack.pushPathByName('Cutting', null, false);
              }
            }else if(this.functionAreaName == '图像识别'){

                  this.pathStack.pushPathByName('ImageRecognitionResult', null, false);

            }

          }).catch((err: string) => {
            console.info('arrayBuffer获取失败:' + err)
          })

        } else {
          console.error('CameraDemo byteBuffer is null');
          return;
        }
      });
    });
  }

  printCameraOutputCapability(cameraOutputCapability: camera.CameraOutputCapability) {
    let previewProfileArr: Array<camera.Profile> = cameraOutputCapability.previewProfiles;
    let photoProfileArr: Array<camera.Profile> = cameraOutputCapability.photoProfiles;
    let videoProfileArr: Array<camera.VideoProfile> = cameraOutputCapability.videoProfiles;
    let supportedMetadataObjectTypeArr: Array<camera.MetadataObjectType> = cameraOutputCapability.supportedMetadataObjectTypes;
    previewProfileArr.forEach((value: camera.Profile, index: number) => {
      console.info(`CameraDemo 支持的预览尺寸: [${value.size.width},${value.size.height}]`);
    })
    photoProfileArr.forEach((value: camera.Profile, index: number) => {
      console.info(`CameraDemo 支持的拍照尺寸: [${value.size.width},${value.size.height}]`);
    })
    videoProfileArr.forEach((value: camera.VideoProfile, index: number) => {
      console.info(`CameraDemo 支持的录像尺寸: [${value.size.width},${value.size.height}], 支持的帧率范围: [${value.frameRateRange.min},${value.frameRateRange.max}]`);
    })
    supportedMetadataObjectTypeArr.forEach((value: camera.MetadataObjectType, index: number) => {
      console.info(`CameraDemo 支持的metadata流类型: ${value}`);
    })
  }

  releaseCamera() {
    if (this.cameraInput) {
      this.cameraInput.close()
    }
    if (this.previewOutput) {
      this.previewOutput.release()
    }
    if (this.photoOutput) {
      this.photoOutput.release()
    }
    if (this.cameraSession) {
      this.cameraSession.release()
    }
  }

}