
import { AppStorageV2, prompt } from '@kit.ArkUI';
import WindowManager from '../utils/WindowManager';
import { AGREEMENT_ACCEPTED_KEY } from '../common/StorageKeys';
import { common } from '@kit.AbilityKit';
import { preferences } from '@kit.ArkData';

export interface  xieyiParmas{
  url:string,
  title:string,
}
@Builder
export function FirstPageBuilder(){
  FirstPage()// 修正1：标签调用组件
}

@Component
export struct FirstPage { // 修正2：移除多余括号
  // 修正3：路由栈初始化为null，不手动new
  pathStack: NavPathStack = AppStorageV2.connect(NavPathStack, 'navStack', () => new NavPathStack())!
  // 优化：设默认标题（或保留空值，跳转时传参）
  name: string = '干垃圾';
  @State showAgreementDialog: boolean = false; // 控制弹窗显示，默认不显示
  @State isAgreed: boolean = false; // 是否同意协议
  private dataPreferences: preferences.Preferences | null = null;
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
  async aboutToAppear(): Promise<void> {
    // 设置沉浸式状态栏，让状态栏透明

    
    // 初始化持久化存储
    try {
      const context = getContext(this) as common.UIAbilityContext;
      if (context) {
        this.dataPreferences = await preferences.getPreferences(context, 'agreement_prefs');
        // 检查用户是否已经同意协议
        const hasAgreed = await this.dataPreferences.get(AGREEMENT_ACCEPTED_KEY, false) as boolean;
        if (hasAgreed) {
          // 如果已同意，不显示弹窗，直接显示背景图，2秒后跳转
          this.showAgreementDialog = false;
          setTimeout(() => {
            this.getValidPathStack()?.replacePathByName('Layout',null, false)
          }, 2000);
        } else {
          // 如果未同意，显示弹窗
          this.showAgreementDialog = true;
        }
      }
    } catch (error) {
      console.error('读取协议状态失败:', error);
      // 如果读取失败，默认显示弹窗
      this.showAgreementDialog = true;
    }
  }

  // 同意协议
  async handleAgree(): Promise<void> {
    if (!this.isAgreed) {
      prompt.showToast({ message: '请阅读并勾选协议' });
      return;
    }
    try {
      // 保存用户同意状态到持久化存储
      if (this.dataPreferences) {
        await this.dataPreferences.put(AGREEMENT_ACCEPTED_KEY, true);
        await this.dataPreferences.flush();
      }
      // 关闭弹窗，显示背景图
      this.showAgreementDialog = false;
      // 2秒后自动跳转到Layout页面
      setTimeout(() => {
        this.getValidPathStack()?.replacePathByName('Layout',null, false)
      }, 2000);
    } catch (error) {
      console.error('保存协议状态失败:', error);
    }
  }

  // 拒绝协议
  handleReject(): void {
    // 拒绝协议，直接退出应用
    try {
      const context = getContext(this) as common.UIAbilityContext;
      if (context) {
        context.terminateSelf();
      }
    } catch (error) {
      console.error('退出应用失败:', error);
    }
  }

  @Builder
  AgreementDialog() {
    Stack({ alignContent: Alignment.Center }) {
      // 背景遮罩
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0,0,0,0.5)')
        .onClick(() => {
          // 点击遮罩不关闭弹窗，必须选择同意或拒绝
        })

      // 弹窗内容
      Column() {
        // 四叶草图标（2x2网格）
        Image($r('app.media.app_icon')).width(60).height(60)
        .margin({ top: 24, bottom: 16 })
        // 标题
        Text('垃圾分类管家')
          .fontSize(16)
          .fontColor('#1F1F1F')
          .fontWeight(FontWeight.Medium)
          .margin({ bottom: 10 })


          Column({ space:0.4 }) {
            Text('感谢您使用本软件！为了帮助您安全使用产品和服务，请您在使用前务必仔细阅读《用户协议》与《隐私政策》, 我们将严格遵守您同意的各项条款使用您的信息，特向您说明如下:')
              .fontSize(12)
              .fontColor('#666666')
              .lineHeight(14)
              .margin({ bottom: 20 })
            Text('1. 获取手机信息权限：用于获取设备IMEI，以便为您提供服务。')
              .fontSize(12)
              .fontColor('#666666')
              .lineHeight(14)
            Text('2. 获取文件存储权限：用于读取和写入文件。')
              .fontSize(12)
              .fontColor('#666666')
              .lineHeight(14)
            Text('3. 获取相机权限：用于拍摄照片，识别图片中的垃圾类型。')
              .fontSize(12)
              .fontColor('#666666')
              .lineHeight(14)
            Text('4. 获取麦克风权限：用于录制音频，识别音频内容中的垃圾类型。')
              .fontSize(12)
              .fontColor('#666666')
              .lineHeight(14)
            Text('更多详情请查看《用户协议》与《隐私政策》。')
              .fontSize(12)
              .fontColor('#666666')
              .lineHeight(14)
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)

        .height(200)
        .padding({ left: 20, right: 20, bottom: 20 })

        // 复选框
        Row() {
          Checkbox()
            .select(this.isAgreed)
            .onChange((value: boolean) => {
              this.isAgreed = value;
            })
          Text('阅读、接受')
            .fontSize(14)
            .fontColor('#666666')
            .margin({ left: 8 })
          Text('《用户协议》')
            .fontSize(14)
            .fontColor('#F2855E')
            .onClick(() => {
              this.getValidPathStack()?.pushPathByName('yonghu', {
                url: 'http://privacy.csweimei.cn/user/yhxy.html?appname=垃圾分类管家',
                title: '用户协议'
              } as xieyiParmas)
            })
          Text('与')
            .fontSize(14)
            .fontColor('#666666')
          Text('《隐私协议》')
            .fontSize(14)
            .fontColor('#F2855E')
            .onClick(() => {
              this.getValidPathStack()?.pushPathByName('yinsi', {
                url: 'http://privacy.csweimei.cn/my/demo_ljfl.html?name=垃圾分类管家',
                title: '隐私协议'
              } as xieyiParmas)
            })
        }
        .width('100%')
        .padding({ left: 20, right: 20, bottom: 20 })
        .justifyContent(FlexAlign.Center)

        // 按钮区域
        Column({ }) {
          // 同意按钮
          Button('同意')
            .width('100%')
            .height(44)
            .fontSize(16)
            .fontColor('#FFFFFF')
            .backgroundColor( '#FF6B35' )
            .borderRadius(0)
            .enabled(this.isAgreed)
            .onClick(() => {
              this.handleAgree();
            })

          // 拒绝按钮
          Button('拒绝')
            .width('100%')
            .height(44)
            .fontSize(16)
            .fontColor('#1F1F1F')
            .backgroundColor('#FFFFFF')
            .border({ width: 1, color: '#E6E6E6' })
            .borderRadius(0)
            .type(ButtonType.Normal)
            .onClick(() => {
              this.handleReject();
            })
        }
        .width('100%')
        .padding({ left: 20, right: 20, bottom: 24 })
      }
      .width('85%')
      .backgroundColor('#FFFFFF')
      .borderRadius(16)
      .alignItems(HorizontalAlign.Center)
    }
    .width('100%')
    .height('100%')
  }

  build() {
    NavDestination() {
      Stack() {
        // 背景图充满整个页面
        Image($r('app.media.first'))
          .width('100%')
          .height('100%')
          .objectFit(ImageFit.Cover)

        // 弹窗
        if (this.showAgreementDialog) {
          this.AgreementDialog()
        }
      }
      .width('100%')
      .height('100%')
    }
    .backgroundColor(Color.Transparent)
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM, ])
    .hideBackButton(true) // 隐藏系统默认返回按钮
    .onReady((ctx: NavDestinationContext) => {
      this.pathStack = ctx.pathStack;
    })
  }

}