import { AbilityConstant, ConfigurationConstant, UIAbility, Want } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { window } from '@kit.ArkUI';
import WindowManager from '../utils/WindowManager';
import { ZztSDK } from '@zztsdk/zztcore';
import mobShare from '@zztsdk/sharesdk';
import { md5EncryptSync } from '@abner/security';
import bundleManager from '@ohos.bundle.bundleManager';
const DOMAIN = 0x0000;

export default class EntryAbility extends UIAbility {
  async onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): Promise<void> {
    this.context.getApplicationContext().setColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_NOT_SET);
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onCreate');
    //初始化第三方MobSDK
    ZztSDK.init(this.context, "2be7cd298ba30", "8d2b8962d4d218d6d873df50454e39db")
    ZztSDK.submitPolicyGrantResult(true);
    //设置授权需要的UIAbilityContext放在初始化之后调用
    await mobShare.ShareSDK.getInstance().setUIAbilityContext(this.context)
    //接收三方平台回调方法
    mobShare.ShareSDK.getInstance().handlerWant(want,this.context)
    let bundleInfo = bundleManager.getBundleInfoForSelfSync(bundleManager.BundleFlag.GET_BUNDLE_INFO_WITH_SIGNATURE_INFO);
    let fingerprint = bundleInfo.signatureInfo.fingerprint.toLowerCase() // 获取 fingerprint

    let md5 = md5EncryptSync(fingerprint)
    console.log("fingerprint:",md5)
    this.context.getApplicationContext().setColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_NOT_SET);
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onCreate');

  }
  async onNewWant(want: Want, launchParam: AbilityConstant.LaunchParam): Promise<void> {
    //接收三方平台回调方法
    mobShare.ShareSDK.getInstance().handlerWant(want, this.context)
    // this.handleWeChatCallIfNeed(want)
  }
  onDestroy(): void {
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onDestroy');
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    WindowManager.immerseFullScreenSync(windowStage)
    // Main window is created, set main page for this ability
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onWindowStageCreate');

    windowStage.loadContent('pages/Index', (err) => {
      if (err.code) {
        hilog.error(DOMAIN, 'testTag', 'Failed to load the content. Cause: %{public}s', JSON.stringify(err));
        return;
      }
      hilog.info(DOMAIN, 'testTag', 'Succeeded in loading the content.');
    });
  }

  onWindowStageDestroy(): void {
    // Main window is destroyed, release UI related resources
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onWindowStageDestroy');
  }

  onForeground(): void {
    // Ability has brought to foreground
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onForeground');
  }

  onBackground(): void {
    // Ability has back to background
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onBackground');
  }
}