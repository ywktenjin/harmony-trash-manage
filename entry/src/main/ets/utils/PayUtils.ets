import { AxiosError, AxiosResponse } from "@ohos/axios";
import { isVip } from "../api/AxiosService";
import { PreferencesUtil } from "@pura/harmony-utils";
import { IsVipStatus } from "../bean/TypeBean";

export class PayUtils {

  /**
   * 获取并更新用户VIP状态
   */
  static getUserVipStatus(UserID: string) {
    isVip({userPhone: UserID, appName: '扫描宝' }).then((res: AxiosResponse) => {
      let vipInfo: IsVipStatus = JSON.parse(JSON.stringify(res)) as IsVipStatus
      AppStorage.setOrCreate('IsVipStatus',vipInfo)
      PreferencesUtil.putSync('IsVipStatus',vipInfo) //保存用户信息
      console.info('IsVipStatus' + JSON.stringify(vipInfo))
    }).catch((e: AxiosError) => {
      console.log('IsVipStatus获取失败',e)
    })
  }
}