import fs from '@ohos.file.fs';
import { util } from '@kit.ArkTS';
import { picker } from '@kit.CoreFileKit';
import { FileUtil, ToastUtil } from '@pura/harmony-utils';
import { BusinessError, pasteboard } from '@kit.BasicServicesKit';
import { abilityAccessCtrl, bundleManager, common, PermissionRequestResult, Permissions, Want } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { media } from '@kit.MediaKit';

const DOMAIN = 0x0000;
const TAG = 'Utils';

/**
 * 将源文件sourceUri复制到目标路径destinationPath
 * @param sourceUri
 * @param destinationPath
 */
export function copyFile(sourceUri: string, destinationPath: string) {
  let sourceFile: fs.File | null = null;
  let destFile: fs.File | null = null;

  try {
    sourceFile = fs.openSync(sourceUri, fs.OpenMode.READ_ONLY);
    destFile = fs.openSync(destinationPath, fs.OpenMode.READ_WRITE | fs.OpenMode.CREATE);
    fs.copyFileSync(sourceFile.fd, destFile.fd);
  } catch (err) {
    console.error(`Failed to copy file：${err.message}`);
    // hilog.error(0x0000, 'CopyFile', `Failed to copy file：${err.message}`);
  } finally {
    if (sourceFile) {
      fs.closeSync(sourceFile);
    }
    if (destFile) {
      fs.closeSync(destFile);
    }
  }
}

// }

/**
 * 获取此刻年月日时分秒信息 格式类似'20250416_102534'
 * @returns util.format('%s%s%s_%s%s%s', YEAR, MONTH, DAY, HOURS, MINUTES, SECONDS)
 */
export function getCurrentDateTime(): string {
  const NOW = new Date();

  const YEAR = NOW.getFullYear();
  const MONTH = String(NOW.getMonth() + 1).padStart(2, '0'); // 月份从0开始，所以加1
  const DAY = String(NOW.getDate()).padStart(2, '0');
  const HOURS = String(NOW.getHours()).padStart(2, '0');
  const MINUTES = String(NOW.getMinutes()).padStart(2, '0');
  const SECONDS = String(NOW.getSeconds()).padStart(2, '0');

  return util.format('%s%s%s_%s%s%s', YEAR, MONTH, DAY, HOURS, MINUTES, SECONDS);
}

/**
 * 选择文件路径并保存文件
 * @param newFileName
 * @param sourcePath
 */
export function saveToFile(context: Context, newFileName: string, sourcePath: string) {
  let documentPicker = new picker.DocumentViewPicker(context);

  if (newFileName === '') {
    return;
  }
  let documentSaveOptions = new picker.DocumentSaveOptions();
  documentSaveOptions.newFileNames = [newFileName];
  documentPicker.save(documentSaveOptions).then((documentSaveResult: string[]) => {
    console.info('saveToFile', 'DocumentViewPicker.save successfully, documentSaveResult uri: ' +
    JSON.stringify(documentSaveResult));
    if (documentSaveResult.length !== 0) {
      documentSaveResult.forEach((path: string) => {
        copyFile(sourcePath, path);
      })
      ToastUtil.showShort('保存成功')
    }
  }).catch((err: BusinessError) => {
    console.debug('saveToFile:DocumentViewPicker.save failed with err: ' + JSON.stringify(err));
  });
}


export function toDateStr(mtime: number): string {
  let date = new Date(mtime * 1000);
  let years = date.getFullYear();
  let month = date.getMonth() + 1;
  let day = date.getDate();
  let hours = date.getHours();
  let minutes = date.getMinutes();
  return `${toStr(years)}/${toStr(month)}/${(toStr(day))}  ${toStr(hours)}:${toStr(minutes)}`;
}


export function toDateStrYMD(mtime: number): string {
  let date = new Date(mtime * 1000);
  let years = date.getFullYear();
  let month = date.getMonth() + 1;
  let day = date.getDate();
  return `${toStr(years)}年${toStr(month)}月${(toStr(day))}日`;
}


/**
 * 时间转换
 * @param size
 * @returns
 */
export function toTimeStr(size: number) {
  let duration = Math.round(size / (48000 * 2 * 1));
  let seconds = duration % 60;
  let minutes = Math.floor(duration / 60) % 60;
  let hours = Math.floor(duration / 3600);
  return `${toStr(minutes)}:${toStr(seconds)}`;
}


export function toStr(value: number): string {
  return value >= 10 ? value.toString() : '0' + value;
}

// 入参为ArrayBuffer，可转换为Uint8Array后再转base64
export function arrayBuffer2Base64(arrayBuffer: ArrayBuffer): string {
  return uint8Array2Base64(new Uint8Array(arrayBuffer));
}

// 入参为Uint8Array
export function uint8Array2Base64(uint8Array: Uint8Array): string {
  let base64Helper = new util.Base64Helper();
  return base64Helper.encodeToStringSync(uint8Array);
}

export async function getAudioTime(audioPath: string) {
  let avMetadataExtractor: media.AVMetadataExtractor = await media.createAVMetadataExtractor();

  // 打开文件并设置fdSrc
  let file = fs.openSync(audioPath);
  avMetadataExtractor.fdSrc = {
    fd: file.fd,
    offset: 0, // 文件偏移量
  };
  let metadata: media.AVMetadata = await avMetadataExtractor.fetchMetadata();
  let duration: string | undefined = metadata.duration; // 单位：毫秒

  //string|undefined转成number
  let audioTime = duration ? parseInt(duration) : 0;

  console.info(`音频时长：${duration} ms`);


  avMetadataExtractor.release(); // 释放资源

  return audioTime;
}

export async function getAudioTimeMS(audioPath: string) {
  let avMetadataExtractor: media.AVMetadataExtractor = await media.createAVMetadataExtractor();

  // 打开文件并设置fdSrc
  let file = fs.openSync(audioPath);
  avMetadataExtractor.fdSrc = {
    fd: file.fd,
    offset: 0, // 文件偏移量
  };
  let metadata: media.AVMetadata = await avMetadataExtractor.fetchMetadata();
  let duration: string | undefined = metadata.duration; // 单位：毫秒

  //string|undefined转成number
  let audioTime = duration ? parseInt(duration) : 0;
  console.info(`音频时长：${duration} ms`);

  avMetadataExtractor.release(); // 释放资源


  let endTime = ""
  //将毫秒转换为时分秒
  let minutes = Math.floor(audioTime / 1000 / 60) % 60;
  let seconds = Math.floor(audioTime / 1000) % 60;
  if (minutes < 10) {
    if (seconds < 10) {
      endTime = `0${minutes}:0${seconds}`;
    }else {
      endTime = `0${minutes}:${seconds}`;
    }
  }else {
    if (seconds < 10) {
      endTime = `${minutes}:0${seconds}`;
    }else {
      endTime = `${minutes}:${seconds}`;
    }
  }

  console.info(`minutes：${minutes} : ${seconds}`);

  return endTime;
}


/**
 * 获取版本号
 */
export async function  VerSionNum():Promise<string> {
  // 获取应用版本号
  try {
    const bundleInfo =
      await bundleManager.getBundleInfoForSelf(bundleManager.BundleFlag.GET_BUNDLE_INFO_WITH_APPLICATION)
    return bundleInfo.versionName
  } catch (error) {
    console.error('Failed to get version name: ' + JSON.stringify(error))
    return ''
  }
}

export async function Copy(str:string){
  // 复制备案号
  let pastData = pasteboard.createData(pasteboard.MIMETYPE_TEXT_PLAIN, str)
  let systemPasteboard = pasteboard.getSystemPasteboard();
  await systemPasteboard.setData(pastData); // 使用正确的 PasteData 类型
  ToastUtil.showShort("复制成功")
}


 export async function goToBeiAn(context: common.UIAbilityContext,beiAnStr:string){
    Copy(beiAnStr)

  //跳转到https://beian.miit.gov.cn/
  let want: Want = {
    action: 'ohos.want.action.viewData',
    entities: ['entity.system.browsable'],
    uri: 'https://beian.miit.gov.cn/',
  }
   context.startAbility(want)
}


