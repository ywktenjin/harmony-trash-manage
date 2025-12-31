import fs from '@ohos.file.fs';
import { BusinessError } from '@kit.BasicServicesKit';
import { PermissionManageUtils } from './PermissionManageUtils';

/**
 *  用户文件访问工具
 * @author www.icheny.cn
 */
export class PermissionUtils {
  static async openGallery(onSuccess: (success: string) => void, onFailed: (error: string) => void) {
    try {

      const granted = await PermissionManageUtils.request(['ohos.permission.WRITE_MEDIA', 'ohos.permission.READ_MEDIA'])
      if (!granted) {
        setTimeout(() => {
          AlertDialog.show({
            title: '温馨提示',
            message: '您已拒绝授予存储权限，是否允许前往设置中心授予权限？',
            autoCancel: false,
            alignment: DialogAlignment.Center,
            primaryButton: {
              value: '拒绝',
              action: () => {
                onFailed("用户拒绝授予存储权限");
              }
            },
            secondaryButton: {
              fontColor: Color.Red,
              value: '允许',
              action: () => {
                PermissionManageUtils.openPermissionSettingsPage()
                onFailed("用户需要前往设置中心授予存储权限");
              }
            }
          })
        }, 100)
        return
      }
      onSuccess("成功授权")
    } catch (error) {
      let err: BusinessError = error as BusinessError
      console.error('PhotoViewPicker failed with err: ' + JSON.stringify(err))
      onFailed(err.message)
    }
  }

  static async openCamera(onSuccess: (uri: string) => void, onFailed: (error: string) => void) {
    try {
      const granted = await PermissionManageUtils.request(['ohos.permission.CAMERA'])
      if (!granted) {
        setTimeout(() => {
          AlertDialog.show({
            title: '温馨提示',
            message: '您已拒绝授予相机权限，是否允许前往设置中心授予权限？',
            autoCancel: false,
            alignment: DialogAlignment.Center,
            primaryButton: {
              value: '拒绝',
              action: () => {
                onFailed("用户拒绝授予相机权限");
              }
            },
            secondaryButton: {
              fontColor: Color.Red,
              value: '允许',
              action: () => {
                PermissionManageUtils.openPermissionSettingsPage()
                onFailed("用户需要前往设置中心授予相机权限");
              }
            }
          })
        }, 100)
        return
      }
      onSuccess("成功授权")
    } catch (error) {
      let err = error as BusinessError
      console.error(`the pick call failed. error code: ${err.code}`)
      onFailed(err.message)
    }
  }


  static async openGalleryAndCamera(onSuccess: (success: string) => void, onFailed: (error: string) => void) {
    try {

      const granted = await PermissionManageUtils.request(['ohos.permission.READ_MEDIA','ohos.permission.CAMERA'])
      if (!granted) {
        setTimeout(() => {
          AlertDialog.show({
            title: '温馨提示',
            message: '您已拒绝授予存储权限和相机权限，是否允许前往设置中心授予权限？',
            autoCancel: false,
            alignment: DialogAlignment.Center,
            primaryButton: {
              value: '拒绝',
              action: () => {
                onFailed("用户拒绝授予存储权限和相机权限");
              }
            },
            secondaryButton: {
              fontColor: Color.Red,
              value: '允许',
              action: () => {
                PermissionManageUtils.openPermissionSettingsPage()
                onFailed("用户需要前往设置中心授予存储权限和相机权限");
              }
            }
          })
        }, 100)
        return
      }
      onSuccess("成功授权")
    } catch (error) {
      let err: BusinessError = error as BusinessError
      console.error('PhotoViewPicker failed with err: ' + JSON.stringify(err))
      onFailed(err.message)
    }
  }


  // 麦克风二次确认授权
  static async openMicrophone(onSuccess: (success: string) => void, onFailed: (error: string) => void) {
    try {

      const granted = await PermissionManageUtils.request(['ohos.permission.MICROPHONE'])
      if (!granted) {
        setTimeout(() => {
          AlertDialog.show({
            title: '温馨提示',
            message: '您已拒绝授予麦克风权限，是否允许前往设置中心授予权限？',
            autoCancel: false,
            alignment: DialogAlignment.Center,
            primaryButton: {
              value: '拒绝',
              action: () => {
                onFailed("用户拒绝授予麦克风权限");
              }
            },
            secondaryButton: {
              fontColor: Color.Red,
              value: '允许',
              action: () => {
                PermissionManageUtils.openPermissionSettingsPage()
                onFailed("用户需要前往设置中心授予麦克风权限");
              }
            }
          })
        }, 100)
        return
      }
      onSuccess("成功授权")
    } catch (error) {
      let err: BusinessError = error as BusinessError
      console.error('PhotoViewPicker failed with err: ' + JSON.stringify(err))
      onFailed(err.message)
    }
  }


  /**
   * 外部文件授权
   */
  static async getDevicesFile(){

  }

  /**
   * file开头路径文件外部APP不能直接进行访问，需拷贝到APP目录下的沙箱文件中目录才能访问读取
   */
  static async copyFileToCache(uri: string): Promise<string> {
    try {
      const index = uri.lastIndexOf('.')
      let fileType = index < 0 ? '.jpg' : uri.substring(index)
      if (fileType.length < 1) {
        fileType = '.jpg'
      }
      let dir = getContext().cacheDir + '/pictures'
      if (!fs.accessSync(dir)) {
        fs.mkdirSync(dir)
      }
      let newPath = dir + `/${new Date().getTime()}${fileType}`
      // 将文件拷贝到应用沙箱目录
      const file = fs.openSync(uri, fs.OpenMode.READ_ONLY)
      await fs.copyFile(file.fd, newPath)
      return `file://${newPath}`
    } catch (err) {
      console.info(`PhotoViewPicker:open file failed with error message: ${err.message}, error code: ${err.code}`)
    }
    return ""
  }
}