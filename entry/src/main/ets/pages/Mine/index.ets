import { shaEncryptSync } from '@abner/security';
import { AppStorageV2, prompt, promptAction } from '@kit.ArkUI';
import { HashMap } from '@kit.ArkTS';
import mobShare from '@zztsdk/sharesdk';
import { AxiosResponse } from '@ohos/axios';
import { getLogin, getWXLogin, cancelAccount } from '../../api/AxiosService';
import { common } from '@kit.AbilityKit';
import { xieyiParmas } from '../FirstPage';
import { USER_INFO_STORAGE_KEY } from '../../common/StorageKeys';
import { UserInfoType } from '../../bean/TypeBean';
  import { PreferencesUtil } from '@pura/harmony-utils';

interface LoginResponse {
  data?: UserInfoType;
}

interface PlatformDb {
  getOpenID(): string;
  getUserName(): string;
  getUserIcon(): string;
}

@Builder
export function MineBuilder() {
  Mine()
}

@Component
export struct Mine {
  @State private avatarUrl: string = '';
  @State private nickName: string = '';
  @State showLogoutDialog: boolean = false
  @State logoutDialogTitle: string = '是否注销登录?'
  @State showLoginDialog: boolean = false
  pathStack: NavPathStack = AppStorageV2.connect(NavPathStack, 'navStack', () => new NavPathStack())!
  name: string = '我的';
  @State value: string = '';
  @State userInfo: UserInfoType | null = null;
  @State showLoginLoading: boolean = false;
  // 动态查询当前有效的 NavPathStack
  async doMd(str: string | undefined) {
    if (!str) {
      return ''
    }
    let sha1 = shaEncryptSync(str,'SHA1')
    return sha1.toString()
  }
  // 使用AppStorage存储用户信息userInfo这个是qq或微信的个人信息
  async aboutToAppear() {
    this.setQQDevInfo()
    this.setWechatDevInfo()
    this.loadUserInfo()
  }
  async remove() {
    (await mobShare.ShareSDK.getInstance().getPlatformAsync(mobShare.Platform.QQ)).removeAccount()
  }
  async remove1() {
    (await mobShare.ShareSDK.getInstance().getPlatformAsync(mobShare.Platform.Wechat)).removeAccount()
  }
  async remove2() {
    (await mobShare.ShareSDK.getInstance().getPlatformAsync(mobShare.Platform.HUAWEI)).removeAccount()
  }
  private loadUserInfo() {
    try {
      const stored = PreferencesUtil.getStringSync(USER_INFO_STORAGE_KEY, '');
      if (stored) {
        this.userInfo = JSON.parse(stored) as UserInfoType;
      } else {
        this.userInfo = null;
      }
    } catch (error) {
      console.error('解析本地用户信息失败:', error);
      this.userInfo = null;
    }
  }
  private async setWechatDevInfo(): Promise<boolean> {
    let map = new HashMap<string, Object>()
    map.set(mobShare.Platform_Info.APP_KEY, "wx7869e1caa0a692b4")
    map.set(mobShare.Platform_Info.APP_SECRET, "ec7afceabfab47a4910ace41bec82bf0")
    console.info("setWechatDevInfo")
    return mobShare.ShareSDK.getInstance().setPlatformDevInfoAsync(mobShare.Platform.Wechat, map)
  }

  async setQQDevInfo(): Promise<boolean> {
    let map = new HashMap<string, Object>()
    map.set(mobShare.Platform_Info.APP_ID, "1109651409")
    map.set(mobShare.Platform_Info.APP_KEY, "p6uHEaZFJ0BZjOVJ")
    map.set(mobShare.Platform_Info.REDIRECT_URL, "www")
    console.info("setQQDevInfo")
    return mobShare.ShareSDK.getInstance().setPlatformDevInfoAsync(mobShare.Platform.QQ, map)
  }
  // qq授权
  async qqAuthorize(){
    // this.isLoading = true
    let plat = await mobShare.ShareSDK.getInstance().getPlatformAsync(mobShare.Platform.QQ)
    let receive: mobShare.PlatformActionListener = {
      onComplete: (platform: mobShare.IPlatform, action: number, res: Map<string, Object>) => {
        let userInfo = platform.getDb()
        let loginStr =`nickname=${userInfo.getOpenID()}&open_id=${userInfo.getUserName()}&headurl=${userInfo.getUserIcon()}&appid=6XEjaj9vNbt9a4w4`
        //将获取到的数据传入登录接口
        let sign = this.doMd(loginStr)
        // 将获取到的数据传入登录接口
        this.setLoginLoading(true);
        getLogin({
          open_id: userInfo.getOpenID() || '',
          nickname: userInfo.getUserName() || '',
          headurl: userInfo.getUserIcon() || '',
          appid: 'IuyacYs67fos4HuP',

        }).then(async (res:AxiosResponse)=>{
          const newUserInfo = this.buildUserInfoFromPlatform(platform, res.data as UserInfoType | undefined)
          this.persistUserInfo(newUserInfo)
          this.setLoginLoading(false);
        }).catch((err: Error) => {
          console.error('QQ登录失败:', err)
          prompt.showToast({ message: '登录失败，请重试' })
          this.setLoginLoading(false);
          // this.isLoading = false
        })
      },

      onError: (platform: mobShare.IPlatform, action: number, error: Error) => {
        console.error('QQ授权失败:', error)
        prompt.showToast({ message: '授权失败，请重试' })
        // this.isLoading = false
      },
      onCancel: (platform: mobShare.IPlatform, action: number) => {
        // this.isLoading = false
      }
    }
    mobShare.ShareSDK.getInstance().setUIAbilityContext(getContext(this) as common.UIAbilityContext)
    plat.setPlatformActionListener(receive)
    plat.showUser()

  }
  async hmAuthorize(){
    // this.isLoading = true
    let plat = await mobShare.ShareSDK.getInstance().getPlatformAsync(mobShare.Platform.HUAWEI)
    let receive: mobShare.PlatformActionListener = {
      onComplete: (platform: mobShare.IPlatform, action: number, res: Map<string, Object>) => {
        //成功回调，获取用户信息：platform.getDb().exportData()
        let userInfo = platform.getDb()
        let loginStr =`nickname=${userInfo.getOpenID()}&open_id=${userInfo.getUserName()}&headurl=${userInfo.getUserIcon()}&appid=6XEjaj9vNbt9a4w4`
        //将获取到的数据传入登录接口
        let sign = this.doMd(loginStr)
        //将获取到的数据传入登录接口
        this.setLoginLoading(true);
        getWXLogin({
          open_id: userInfo.getOpenID() || '',
          nickname: userInfo.getUserName() || '',
          headurl: userInfo.getUserIcon() || '',
          appid: 'IuyacYs67fos4HuP',
        }).then(async (res:AxiosResponse)=>{
          const newUserInfo = this.buildUserInfoFromPlatform(platform, res.data as UserInfoType | undefined)
          this.persistUserInfo(newUserInfo)
          this.setLoginLoading(false);
        }).catch((err: Error) => {
          console.error('华为登录失败:', err)
          prompt.showToast({ message: '登录失败，请重试' })
          this.setLoginLoading(false);
          // this.isLoading = false
        })
      },

      onError: (platform: mobShare.IPlatform, action: number, error: Error) => {
        console.error('华为授权失败:', error)
        prompt.showToast({ message: '授权失败，请重试' })
        // this.isLoading = false
      },
      onCancel: (platform: mobShare.IPlatform, action: number) => {
        // this.isLoading = false
      }
    }
    mobShare.ShareSDK.getInstance().setUIAbilityContext(getContext(this) as common.UIAbilityContext)
    plat.setPlatformActionListener(receive)
    plat.showUser()

  }

  // // 微信授权
  async wxAuthorize() {
    // this.isLoading = true
    let plat = await mobShare.ShareSDK.getInstance().getPlatformAsync(mobShare.Platform.Wechat)
    let receive: mobShare.PlatformActionListener = {
      onComplete: (platform: mobShare.IPlatform, action: number, res: Map<string, Object>) => {
        //成功回调，获取用户信息：platform.getDb().exportData()
        let userInfo = platform.getDb()
        let loginStr =`nickname=${userInfo.getOpenID()}&open_id=${userInfo.getUserName()}&headurl=${userInfo.getUserIcon()}&appid=6XEjaj9vNbt9a4w4`
        //将获取到的数据传入登录接口
        let sign = this.doMd(loginStr)
        //将获取到的数据传入登录接口
        this.setLoginLoading(true);
        getWXLogin({
          open_id: userInfo.getOpenID() || '',
          nickname: userInfo.getUserName() || '',
          headurl: userInfo.getUserIcon() || '',
          appid: 'IuyacYs67fos4HuP',
        }).then(async (res:AxiosResponse)=>{
          const newUserInfo = this.buildUserInfoFromPlatform(platform, res.data as UserInfoType | undefined)
          this.persistUserInfo(newUserInfo)
          this.setLoginLoading(false);
        }).catch((err: Error) => {
          console.error('微信登录失败:', err)
          prompt.showToast({ message: '登录失败，请重试' })
          this.setLoginLoading(false);
          // this.isLoading = false
        })
      },
      onError: (platform: mobShare.IPlatform, action: number, error: Error) => {
        console.error('微信授权失败:', error)
        prompt.showToast({ message: '授权失败，请重试' })
        // this.isLoading = false
      },
      onCancel: (platform: mobShare.IPlatform, action: number) => {
        // this.isLoading = false
      }
    }
    mobShare.ShareSDK.getInstance().setUIAbilityContext(getContext(this) as common.UIAbilityContext)
    plat.setPlatformActionListener(receive)
    plat.showUser()
  }
  private getValidPathStack(): NavPathStack | null {
    try {
      const info = this.queryNavigationInfo();
      return info?.pathStack || null;
    } catch (e) {
      console.error("queryNavigationInfo failed:", e);
      return null;
    }
  }

  private ensureAgreementAccepted(): boolean {
    if (this.value === '1') {
      return true;
    }
    prompt.showToast({ message: '请先勾选并同意相关协议' });
    return false;
  }

  private normalizeUserId(raw: string | number | undefined): string {
    if (raw === undefined || raw === null) {
      return '';
    }
    return typeof raw === 'string' ? raw : raw.toString();
  }

  private handleLoginSuccess(res: LoginResponse) {
    const userInfo = res?.data;
    const userId = this.normalizeUserId(userInfo?.user_id);
    if (!userId) {
      console.warn('登录返回缺少 user_id:', JSON.stringify(res));
      prompt.showToast({ message: '登录信息异常，请重试' });
      return;
    }
    const normalized: UserInfoType = { user_id: userId };
    this.copyUserInfoFields(normalized, userInfo);
    normalized.user_id = userId;
    this.persistUserInfo(normalized);
    prompt.showToast({ message: '登录成功' });
    this.showLoginDialog = false;
  }

  private buildUserInfoFromPlatform(platform: mobShare.IPlatform, responseData?: UserInfoType): UserInfoType {
    const result: UserInfoType = {};
    this.copyUserInfoFields(result, responseData);
    const db = platform.getDb() as PlatformDb;
    const openId = db.getOpenID();
    const nickname = db.getUserName();
    const icon = db.getUserIcon();
    if (openId) {
      result.open_id = openId;
    }
    if (nickname) {
      result.nickname = nickname;
    }
    if (icon) {
      result.headurl = icon;
    }
    result.appid = 'CLpjxnnW24cKn9NB';
    return result;
  }

  private persistUserInfo(info: UserInfoType) {
    this.userInfo = info;
    try {
      PreferencesUtil.putSync(USER_INFO_STORAGE_KEY, JSON.stringify(info));
    } catch (error) {
      console.error('保存用户信息失败:', error);
    }
    this.showLoginDialog = false;
    this.showLoginLoading = false;
  }

  private setLoginLoading(loading: boolean) {
    this.showLoginLoading = loading;
  }

  private clearUserInfoState() {
    this.userInfo = null;
    this.avatarUrl = '';
    this.nickName = '';
    this.value = '0';
  }

  private async handleLogout() {
    const openId = this.userInfo?.open_id || this.userInfo?.user_id;
    this.showLogoutDialog = false;
    this.clearUserInfoState();
    try {
      PreferencesUtil.deleteSync(USER_INFO_STORAGE_KEY);
    } catch (error) {
      console.error('清除用户信息失败:', error);
    }
    // 清理授权账号（异步执行即可）
    this.remove()
    this.remove1()
    this.remove2()
    await this.cancelAccountRequest(openId);
    promptAction.showToast({ message: '垃圾管理大师：操作成功', duration: 2000 });
  }

  private async cancelAccountRequest(openId?: string) {
    if (!openId) {
      return;
    }
    try {
      await cancelAccount(openId);
    } catch (error) {
      console.error('注销账号接口调用失败:', error);
    }
  }

  private copyUserInfoFields(target: UserInfoType, source?: UserInfoType) {
    if (!source) {
      return;
    }
    target.app_id = source.app_id ?? target.app_id;
    target.tel = source.tel ?? target.tel;
    target.name = source.name ?? target.name;
    target.uid = source.uid ?? target.uid;
    target.pwd = source.pwd ?? target.pwd;
    target.headimg = source.headimg ?? target.headimg;
    target.headurl = source.headurl ?? target.headurl;
    target.src = source.src ?? target.src;
    target.ctime = source.ctime ?? target.ctime;
    target.lastip = source.lastip ?? target.lastip;
    target.lastapp = source.lastapp ?? target.lastapp;
    target.lasttime = source.lasttime ?? target.lasttime;
    target.ukey = source.ukey ?? target.ukey;
    target.agent = source.agent ?? target.agent;
    target.wx_openid = source.wx_openid ?? target.wx_openid;
    target.open_id = source.open_id ?? target.open_id;
    target.appid = source.appid ?? target.appid;
    target.deviceid = source.deviceid ?? target.deviceid;
    target.mac = source.mac ?? target.mac;
    target.nickname = source.nickname ?? target.nickname;
    target.sex = source.sex ?? target.sex;
    target.num = source.num ?? target.num;
    target.user_id = source.user_id ?? target.user_id;
  }

  private ensureLoggedIn(): boolean {
    if (this.userInfo) {
      return true;
    }
    this.showLoginDialog = true;
    prompt.showToast({ message: '请先登录账户' });
    return false;
  }
  build() {
    NavDestination() {
      Stack({ alignContent: Alignment.TopStart }) {
        Column() {
          Row() {
            Text('我的')
              .fontSize(28)
              .fontWeight(FontWeight.Bold)
              .fontColor('#1B1B1B')
          }
          .margin({ top: 10 })
          .width('100%')
          .padding({ left: 24, right: 24, top: 32 })

          Column() {
            Image(this.userInfo?.headimg || this.userInfo?.headurl || $r('app.media.default_avatar'))
              .width(80)
              .height(80)
              .borderRadius(40)
              .margin({ bottom: 12 })
            Text(this.userInfo?.nickname || this.userInfo?.name || '点击登录')
              .fontSize(18)
              .fontColor('#4A4A4A')
          }
          .onClick(() =>{
            if (this.userInfo) {
              return;
            }
            this.showLoginDialog = true
          })
          .width('100%')
          .padding({ top: 32, bottom: 16 })
          .alignItems(HorizontalAlign.Center)

          Column() {
            Row() {
              Row() {
                Image($r('app.media.icon_all_order1'))
                  .width(28)
                  .height(28)
                  .backgroundColor('#F5F5F5')
                  .margin({ right: 16 })
                Text('我的订单')
                  .fontSize(16)
                  .fontColor('#2B2B2B')
              }

              .alignItems(VerticalAlign.Center)

              Image($r('app.media.right'))
                .width(16)
                .height(16)
            }
            .padding({ bottom: 5 })
            .width('100%')
            .height(70)
            .justifyContent(FlexAlign.SpaceBetween)
            .alignItems(VerticalAlign.Center)
            .border({ width: { bottom: 1 }, color: '#F0F0F0' })
            .onClick(() =>{
              if (!this.ensureLoggedIn()) {
                return;
              }
              this.getValidPathStack()?.pushPathByName('MyOrder',null, false)
            })
            Row() {
              Row() {
                Image($r('app.media.p_address'))
                  .width(28)
                  .height(28)
                  .backgroundColor('#F5F5F5')
                  .margin({ right: 16 })
                Text('我的收货地址')
                  .fontSize(16)
                  .fontColor('#2B2B2B')
              }

              .alignItems(VerticalAlign.Center)

              Image($r('app.media.right'))
                .width(16)
                .height(16)
            }
            .padding({ bottom: 5 })
            .width('100%')
            .height(70)
            .justifyContent(FlexAlign.SpaceBetween)
            .alignItems(VerticalAlign.Center)
            .border({ width: { bottom: 1 }, color: '#F0F0F0' })
            .onClick(() =>{
              if (!this.ensureLoggedIn()) {
                return;
              }
              this.getValidPathStack()?.pushPathByName('MyAddress',null, false)
            })
            Row() {
              Row() {
                Image($r('app.media.protection'))
                  .width(28)
                  .height(28)
                  .backgroundColor('#F5F5F5')
                  .margin({ right: 16 })
                Text('我的测试得分')
                  .fontSize(16)
                  .fontColor('#2B2B2B')
              }

              .alignItems(VerticalAlign.Center)

              Image($r('app.media.right'))
                .width(16)
                .height(16)
            }
            .padding({ bottom: 5 })
            .width('100%')
            .height(70)
            .justifyContent(FlexAlign.SpaceBetween)
            .alignItems(VerticalAlign.Center)
            .border({ width: { bottom: 1 }, color: '#F0F0F0' })
            .onClick(() =>{
              if (!this.ensureLoggedIn()) {
                return;
              }
              this.getValidPathStack()?.pushPathByName('AnswerTest',null, false)
            })
            Row() {
              Row() {
                Image($r('app.media.about'))
                  .width(28)
                  .height(28)
                  .backgroundColor('#F5F5F5')
                  .margin({ right: 16 })
                Text('关于我们')
                  .fontSize(16)
                  .fontColor('#2B2B2B')
              }
              .alignItems(VerticalAlign.Center)

              Image($r('app.media.right'))
                .width(16)
                .height(16)
            }
            .onClick(()=>{
              this.getValidPathStack()?.pushPathByName('AboutUs',null, false)
            })
            .padding({ top: 5 })
            .width('100%')
            .height(70)
            .justifyContent(FlexAlign.SpaceBetween)
            .alignItems(VerticalAlign.Center)

            Row() {
              Row() {
                Image($r('app.media.out'))
                  .width(28)
                  .height(28)
                  .backgroundColor('#F5F5F5')
                  .margin({ right: 16 })
                Text('退出登录')
                  .fontSize(16)
                  .fontColor('#2B2B2B')
              }
              .alignItems(VerticalAlign.Center)

              Image($r('app.media.right'))
                .width(16)
                .height(16)
            }
            .width('100%')
            .height(70)
            .justifyContent(FlexAlign.SpaceBetween)
            .alignItems(VerticalAlign.Center)
            .onClick(() => {
              if (!this.ensureLoggedIn()) {
                return;
              }
              this.showLogoutDialog = true
              this.logoutDialogTitle = '是否退出登录?'
          })
          }
          .width('100%')
          .padding({ left: 24, right: 24, bottom: 24 })

          Button('注销账号')
            .margin({top:50})
            .width('90%')
            .height(65)
            .borderRadius(1)
            .fontSize(18)
            .fontColor('#FFFFFF')
            .backgroundColor('#1E88FF')
            .alignSelf(ItemAlign.Center)
            .onClick(() => {
              if (!this.ensureLoggedIn()) {
                return;
              }
              this.showLogoutDialog = true
              this.logoutDialogTitle = '是否注销账号?'
            })
        }
        .width('100%')
        .height('100%')
        .backgroundColor('#FFFFFF')

        if (this.showLogoutDialog) {
          this.LogoutDialog()
        }
        if (this.showLoginDialog) {
          this.LoginDialog()
        }
        if (this.showLoginLoading) {
          this.LoginLoadingBubble()
        }
      }
    }
    .hideBackButton(true)
    .onDisAppear(() => {
      this.showLogoutDialog = false
      this.showLoginDialog = false
    })
    .onReady((ctx: NavDestinationContext) => {
      this.pathStack = ctx.pathStack;
    })
  }

  @Builder
  LoginLoadingBubble() {
    Stack({ alignContent: Alignment.Center }) {
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0,0,0,0.2)')
        .onClick(() => {})

      Column({ space: 8 }) {
        LoadingProgress()
          .color('#FFFFFF')
          .width(32)
          .height(32)
        Text('正在登录…')
          .fontSize(16)
          .fontColor('#FFFFFF')
      }
      .padding({ top: 16, bottom: 16, left: 24, right: 24 })
      .backgroundColor('rgba(0,0,0,0.85)')
      .borderRadius(24)
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  LogoutDialog() {
    Stack({ alignContent: Alignment.Center }) {
      // 背景遮罩
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0,0,0,0.35)')
        .onClick(() => this.showLoginDialog = false)

      // 居中弹窗
      Column() {
        Row() {
          Text(this.logoutDialogTitle)
            .margin({top:-10})
            .fontSize(18)
            .fontColor('#1F1F1F')
            .fontWeight(FontWeight.Medium)
            .textAlign(TextAlign.Start)
        }.width('100%').height(60)
          .margin({ top: 24, bottom: 12, left: 16, right: 16 })

        Row() {
          Row() {
            Text('确定退出')
              .fontSize(16)
              .fontColor('#1F1F1F')
          }
          .height(10)
          .layoutWeight(1)
          .height('100%')
          .justifyContent(FlexAlign.Center)
          .alignItems(VerticalAlign.Center)
          .border({ width: { right: 1 }, color: '#E6E6E6' })
          .onClick(() => {
            this.handleLogout();
          })

          Row() {
            Text('取消')
              .fontSize(16)
              .fontColor('#1F1F1F')
          }
          .layoutWeight(1)
          .height('100%')
          .justifyContent(FlexAlign.Center)
          .alignItems(VerticalAlign.Center)
          .onClick(() => this.showLogoutDialog = false)
        }
        .width('100%')
        .height(56)
        .border({ width: { top: 1 }, color: '#E6E6E6' })
        .backgroundColor('#FFFFFF')
      }
      .alignItems(HorizontalAlign.Start)
      .width('80%')
      .backgroundColor('#FFFFFF')
      .borderRadius(20)
      .clip(true)
    }
    .width('100%')
    .height('100%')
  }
  @Builder
  LoginDialog() {
    Stack({ alignContent: Alignment.Center }) {
      // 背景遮罩
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0,0,0,0.35)')
        .onClick(() => this.showLoginDialog = false)

      // 居中弹窗
      Column() {
        Row() {
          Column(){
            Image($r('app.media.qq')).width(60).height(60)
            Text('QQ').fontSize(14).fontColor('#2b2b2b').margin({top:5})
          }.alignItems(HorizontalAlign.Center).margin({left:-20})
          .onClick(() => {
            if (!this.ensureAgreementAccepted()) {
              return;
            }
            this.qqAuthorize()
          })
          Column(){
            Image($r('app.media.wechat')).width(60).height(60)
            Text('微信').fontSize(14).fontColor('#2b2b2b').margin({top:5})
          }.alignItems(HorizontalAlign.Center).margin({left:-20})
          .onClick(() => {
            if (!this.ensureAgreementAccepted()) {
              return;
            }
            this.wxAuthorize()
          })
          Column(){
            Image($r('app.media.hongmeng')).width(60).height(60).borderRadius(30)
            Text('鸿蒙').fontSize(14).fontColor('#2b2b2b').margin({top:5})
          }.alignItems(HorizontalAlign.Center).margin({left:-20})
          .onClick(() => {
            if (!this.ensureAgreementAccepted()) {
              return;
            }
            this.hmAuthorize()
          })
        }.width('100%').height(80).justifyContent(FlexAlign.SpaceAround)
        .margin({ top: 50, bottom: 12, left: 16, right: 16 })

        Row() {
          Toggle({ type: ToggleType.Checkbox, isOn: this.value === '1' })
            .onChange(( checked) => {
              this.value = checked ? '1' : '0';
            })
            .margin({ right: 6 })
          Text('登录即同意')
            .fontSize(16)
            .fontColor('#2b2b2b')
          Text('《用户协议》')
            .fontSize(16)
            .fontColor('#1E88FF')
            .onClick(() => {
              this.getValidPathStack()?.pushPathByName('yonghu', {
                url: 'http://privacy.csweimei.cn/user/yhxy.html?appname=垃圾分类管家',
                title: '用户协议'
              } as xieyiParmas)
            })
          Text('与')
            .fontSize(16)
            .fontColor('#2b2b2b')
            .margin({ left: 1, right:1 })
          Text('《隐私政策》')
            .fontSize(16)
            .fontColor('#1E88FF')
            .onClick(() => {
              this.getValidPathStack()?.pushPathByName('yinsi', {
                url: 'http://privacy.csweimei.cn/my/demo_ljfl.html?name=垃圾分类管家',
                title: '隐私协议'
              } as xieyiParmas)
            })
        }
        .width('100%')
        .margin({ top: 20, left: 10, right: 16, bottom: 16 })
      }
      .height(220)
      .alignItems(HorizontalAlign.Start)
      .width('90%')
      .backgroundColor('#FFFFFF')
      .borderRadius(20)
      .clip(true)
    }
    .width('100%')
    .height('100%')
  }
}


function clearVipDaysPersistent() {
  throw new Error('Function not implemented.');
}
