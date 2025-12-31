import { pasteboard } from "@kit.BasicServicesKit";
import { Toast } from "./Toast";
import { fileIo } from "@kit.CoreFileKit";
import { util } from "@kit.ArkTS";
import { prompt } from "@kit.ArkUI";
import axios, { AxiosResponse } from "@ohos/axios";
import { md5EncryptSync, shaEncryptSync } from "@abner/security";
import { WordsResultItem } from "../bean/voiceIdentifyServiceBean/VoiceIdentifyBean";


export  const APPID = "20181206000244332"
export  const SECRETKEY = "I9Lnbi_5xhcw0cJC9dCb"

export interface a{
  error_code : string
}

export class PhotoOperationsUtils{

  async doMd(str: string | undefined) {
    let sha1 = shaEncryptSync(str,'SHA1')
    console.log('加密后结果',sha1)
    return sha1.toString()
  }

  getCurrentTimestamp() {
    return new Date().getTime().toString();
  }

  copyText(text: string) {
    const pasteboardData = pasteboard.createData(pasteboard.MIMETYPE_TEXT_PLAIN, text)
    const systemPasteboard = pasteboard.getSystemPasteboard()
    systemPasteboard.setData(pasteboardData) // 将数据放入剪切板
    systemPasteboard.getData().then((data) => {
      if (data) {
        Toast.show('复制成功')
      }else {
        Toast.show('复制失败')
      }
    })
  }

  // 拼接 OCR 结果为单个字符串，每行一个 words
  joinOcrWords(ocrResult: WordsResultItem[]): string {
    return ocrResult.map(item => item.words).join('\n');
  }

  // 将本地图片 URI 转换为 Base64（使用 ImageKit + fileIo）
  async uriToBase64(uri: string): Promise<string> {
    try {
      console.info('piccccc📥 原始 URI:', uri);

      // 1. 直接打开文件（模仿 PreScan）
      const file = fileIo.openSync(uri, fileIo.OpenMode.READ_ONLY);

      // 2. 获取文件大小
      const stat = fileIo.statSync(file.fd);
      const arrayBuffer = new ArrayBuffer(stat.size);

      // 3. 同步读取全部内容
      fileIo.readSync(file.fd, arrayBuffer);

      // 4. 关闭文件
      fileIo.closeSync(file);

      // 5. 转 Uint8Array → Base64（完全模仿 PreScan）
      const uint8Array = new Uint8Array(arrayBuffer);
      const base64Helper = new util.Base64Helper();
      const base64Str = base64Helper.encodeToStringSync(uint8Array);

      // ❗️注意：PreScan 加了 data: 前缀，但百度 OCR 不需要！
      // 所以这里只返回纯 Base64，不加前缀
      console.info('piccccc✅ Base64 生成成功，长度:', base64Str.length);
      return base64Str; // 👈 不加 'data:image/jpeg;base64,'

    } catch (err) {
      console.error('picccccc❌ uriToBase64 转换失败:', JSON.stringify(err));
      throw new Error(`图片转Base64失败: ${err.message || '未知错误'}`);
    }
  }

  async setSign(textContent: string,time_send:string): Promise<string> {
    const timestamp = time_send;
    const appid = APPID;
    const secretKey = SECRETKEY;
    const signStr = appid + textContent + timestamp + secretKey;
    console.log('📝 签名原始字符串:', signStr);
    const sign = md5EncryptSync(signStr);

    console.log('🔑 最终签名:', sign);
    return sign;
  }

  // 👇 辅助函数：延迟（鸿蒙兼容版）
  delay(ms: number): Promise<void> {
    return new Promise(resolve => {
      const id: number = setTimeout(() => {
        clearTimeout(id);
        resolve();
      }, ms);
    });
  }




  /**
   * 将时间戳转换为格式化日期字符串
   * @param {number} timestamp - 时间戳（支持秒或毫秒）
   * @param {string} format - 日期格式，如 'YYYY-MM-DD HH:mm:ss'
   * @returns {string} 格式化后的日期字符串
   */
  timestampToDate(timestamp: number, format = 'YYYY-MM-DD HH:mm:ss') {
    // 判断时间戳是秒还是毫秒：大于 1e12 一般为毫秒
    if (timestamp < 10000000000) {
      timestamp *= 1000; // 转为毫秒
    }

    const date = new Date(timestamp);

    const year = date.getFullYear();
    const month = String(date.getMonth() + 1).padStart(2, '0');
    const day = String(date.getDate()).padStart(2, '0');
    const hour = String(date.getHours()).padStart(2, '0');
    const minute = String(date.getMinutes()).padStart(2, '0');
    const second = String(date.getSeconds()).padStart(2, '0');

    return format
      .replace('YYYY', year.toString())
      .replace('MM', month)
      .replace('DD', day)
      .replace('HH', hour)
      .replace('mm', minute)
      .replace('ss', second);
  }

  //防抖
  debounceAsync(func: () => Promise<void>, delay: number): () => void {
    let timer: number | null = null;
    return () => {
      if (timer !== null) {
        clearTimeout(timer);
      }
      timer = setTimeout(() => {
        func(); // 启动异步任务（不 await，避免阻塞）
        timer = null;
      }, delay);
    };
  }

  // 节流 在规定的时间内，只执行一次
  throttle(func: (event: ClickEvent) => void, delay?: number) {
    let inThrottle: boolean;
    return (event: ClickEvent) => {
      if (!inThrottle) {
        func(event);
        inThrottle = true;
        setTimeout(() => inThrottle = false, delay ? delay : 1000);
      }
    };
  }

}