import { QCloud } from 'qcloudtts'
import fs from '@ohos.file.fs'
import util from '@ohos.util'
import media from '@ohos.multimedia.media'
import { PreferencesUtil } from '@pura/harmony-utils';
import { PostHttpString } from '../api/AxiosService';
import { avPlayerManager } from './AVPlayerManager';


const Tencent_SecretId: string = "Tencent_SecretId";
const Tencent_SecretKey: string = "Tencent_SecretKey";
const Get_Tencent_Data = "http://token.csweimei.cn/orc/PostTencentData"

export interface TencentBean {
  Tencent_Appid: string
  Tencent_SecretId: string
  Tencent_SecretKey: string
}

interface Cache {
  text: string;
  subtitle: QCloud.TTS.Server.Subtitle[];
}


export interface TencentParams {
  //合成语音的源文本，按UTF-8编码统一计算。
  // 中文最大支持150个汉字（全角标点符号算一个汉字）；英文最大支持500个字母（半角标点符号算一个字母）。
  // 示例值：你好
  _text: string
  //音色 ID
  _voice_type: string | number

}

/**
 * 获取腾讯信息
 * @returns
 */
export function GetTencentInfo() {
  PostHttpString(Get_Tencent_Data,"?appname:" + "彩铃大师", (res: string) => {
    let data = JSON.parse(res) as TencentBean;
    console.log('获取腾讯信息' + JSON.stringify(data));
    PreferencesUtil.putSync(Tencent_SecretId, data.Tencent_SecretId)
    PreferencesUtil.putSync(Tencent_SecretKey, data.Tencent_SecretKey)
  }, (error: string) => {

  })
}




export class TencentTextToAudio {
  _result: string = ''
  _enable: boolean = true
  static _token: string = ''
  private builder?: QCloud.TTS.Builder | undefined

  init() {
    this.builder = new QCloud.TTS.Builder;
  this.builder.secretID = 'REPLACE_WITH_TENCENT_SECRET_ID'
   this.builder.secretKey = 'REPLACE_WITH_TENCENT_SECRET_KEY'

    this.builder.token = TencentTextToAudio._token

    this.builder.setApiParam(QCloud.TTS.kEnableSubtitle, false) //是否开启时间戳功能
  }

  /**
   * 销毁实例
   */
  destroy() {
    if (this.builder) {
      // 清理 builder 实例
      this.builder = undefined;
    }
    // 重置相关状态
    this._result = '';
    this._enable = true;
  }


  tencentParams: TencentParams = {
    _text: '',
    _voice_type: ''
  }

  /**
   * 设置合成参数
   * @param params
   */
  setTxtParams(params: TencentParams) {
    this.tencentParams = params
    console.log("选中的参数为："+JSON.stringify(this.tencentParams));
    this.builder?.setApiParam(QCloud.TTS.kText, this.tencentParams._text)
    this.builder?.setApiParam(QCloud.TTS.kVoiceType, this.tencentParams._voice_type)
  }

  /**
   * 设置语速
   *  /**
   * 语速，范围：[-2，6]，分别对应不同语速：
   -2代表0.6倍
   -1代表0.8倍
   0代表1.0倍（默认）
   1代表1.2倍
   2代表1.5倍
   6代表2.5倍
   如果需要更细化的语速，可以保留小数点后 2 位，例如0.5/1.25/2.81等。
   参数值与实际语速转换，可参考代码示例
   示例值：1
   * @param speed
   */
  setTXSpeed(speed: number) {
    let mappedSpeed: number;
    //将0-100转换成[-2，6]
    if (speed <= 50) {
      // 0-50映射到-2-1: mappedSpeed = (speed/50) * 3 - 2
      mappedSpeed = (speed / 50) * 3 - 2;
    } else {
      // 50-100映射到1-6: mappedSpeed = ((speed-50)/50) * 5 + 1
      mappedSpeed = ((speed - 50) / 50) * 5 + 1;
    }
    console.log("设置的语速为："+mappedSpeed);
    this.builder?.setApiParam(QCloud.TTS.kSpeed, mappedSpeed)
  }

  /**
   * 设置音量
   * //音量大小，范围[-10，10]，对应音量大小。默认为0，代表正常音量，值越大音量越高。
   // 示例值：1
   * @param volume
   */
  setTXVolume(volume: number) {
    this.builder?.setApiParam(QCloud.TTS.kVolume, volume)
  }

  async synthesize(filePath:string,success:Function,falied:Function,isPreview: boolean = false) {
    try {
      this._result = ''
      this._enable = false

      console.log("开始合成语音，目标路径:", filePath)
      
      // 确保目标目录存在
      const pathParts = filePath.split('/')
      const fileName = pathParts.pop()
      const dirPath = pathParts.join('/')
      
      try {
        if (!fs.accessSync(dirPath)) {
          console.log("目录不存在，正在创建:", dirPath)
          fs.mkdirSync(dirPath, true) // 递归创建目录
        }
      } catch (dirError) {
        console.error("创建目录失败:", dirError)
        throw new Error(`无法创建目录: ${dirError}`)
      }

      //启动合成任务
      let ret = await this.builder?.build().result
      console.log("腾讯云TTS响应:", JSON.stringify(ret))

      if (!ret?.Response?.Audio) {
        throw new Error("腾讯云TTS返回的音频数据为空")
      }

      // 创建音频文件
      let file = await fs.open(filePath,
        fs.OpenMode.READ_WRITE | fs.OpenMode.CREATE | fs.OpenMode.TRUNC)
      
      let data = await new util.Base64Helper().decode(ret.Response.Audio)
      await fs.write(file.fd, data.buffer)
      await fs.close(file.fd)
      
      console.log("音频文件写入成功:", filePath)
      
      // 创建临时文本文件（可选）
      try {
        const tempFilePath = `${getContext().filesDir}/temp.txt`
        let tempFile = await fs.open(tempFilePath,
          fs.OpenMode.READ_WRITE | fs.OpenMode.CREATE | fs.OpenMode.TRUNC)
        await fs.write(tempFile.fd, JSON.stringify({
          text: this.tencentParams._text,
          requestid: ret.Response.RequestId,
          subtitle: ret.Response.Subtitles,
        }))
        await fs.close(tempFile.fd)
      } catch (tempError) {
        console.warn("创建临时文件失败:", tempError)
        // 临时文件创建失败不影响主流程
      }
      
      this._result = JSON.stringify(ret)
      console.info(`TencentTextToAudio:${this._result}`)
      
      // 根据模式决定是否播放音频
      if (isPreview) {
        // 试听模式：播放音频
        try {
          console.log("试听模式，开始播放音频文件:", filePath)
          // 确保停止当前播放
          await avPlayerManager.stop()
          // 延迟一点时间确保停止完成
          setTimeout(() => {
            avPlayerManager.playByRawSrcNew(filePath)
            console.log("试听音频播放命令已发送")
          }, 100)
        } catch (playError) {
          console.error("试听播放音频失败:", playError)
        }
      } else {
        // 正式合成模式：不自动播放音频
        console.log("音频文件合成成功:", filePath)
        console.log("音频文件已保存，用户可手动播放")
      }

      success(filePath)

    } catch (e) {
      console.error("合成语音过程中发生错误:", e)
      falied(e)
      if (e instanceof QCloud.TTS.SDKError) {
        this._result = `Code: ${e.code}, Message: ${e.message}`
        console.info(`TencentTextToAudio-SDKError:${this._result}`)
      } else {
        this._result = (e as Error).message
        console.info(`TencentTextToAudio-SDKError2:${this._result}`)
      }
    } finally {
      this._enable = true
    }
  }




}