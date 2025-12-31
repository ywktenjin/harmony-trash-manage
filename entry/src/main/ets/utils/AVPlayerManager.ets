import { media } from '@kit.MediaKit';
import fs from '@ohos.file.fs';

class AVPlayerManager {
  private avPlayer: media.AVPlayer | null = null
  private loop: boolean = false
  private currentState: string = 'stopped' // 当前播放状态
  private currentTime: number = 0 // 当前播放时间（秒）
  private duration: number = 0 // 音频总时长（秒）
  private currentPlayingUrl: string = '' // 当前播放的URL
  private stateChangeCallback?: (state: string, url: string) => void // 状态变化回调

  async getAVPlayerInstance() {
    // 如果已存在，直接返回
    if (this.avPlayer !== null) {
      return this.avPlayer
    }
    // 初始化播放器
    const player = await media.createAVPlayer()
    player.on('stateChange', (state) => {
      this.currentState = state
      // 通知状态变化
      if (this.stateChangeCallback) {
        this.stateChangeCallback(state, this.currentPlayingUrl)
      }
      switch (state) {
        case 'initialized':
          player.prepare()
          break;
        case 'prepared':
          player.play()
          break;
        case 'playing':
          break;
        case 'paused':
          break;
        case 'completed':
          if (this.loop === true) {
            player.play() // 播放结束继续播放：循环播放
          } else {
            player.stop() // 播放结束
          }
          break;
        case 'stopped':
          // stopped状态由stop()方法触发
          // URL的清空已经在stop()方法中处理，这里不需要再次清空
          // reset操作会在需要时由外部调用，这里不做自动reset
          break;
        default:
          break;
      }
    })

    // 监听时间更新事件
    player.on('timeUpdate', (time: number) => {
      this.currentTime = time / 1000 // 转换为秒
      if (this.timeUpdateCallback) {
        this.timeUpdateCallback(this.currentTime, this.duration)
      }
    })

    // 监听时长更新事件
    player.on('durationUpdate', (duration: number) => {
      this.duration = duration / 1000 // 转换为秒
      if (this.timeUpdateCallback) {
        this.timeUpdateCallback(this.currentTime, this.duration)
      }
    })
    this.avPlayer = player
    return this.avPlayer
  }

  /**
   * 播放网络URL: http://192.168.1.1/test.mp3
   * 或者沙箱中的文件: /storage/emulated/0/test.mp3
   * rawFdPath: 文件路径|URl
   */
  async playByRawSrc(rawFdPath: string) {
    const player = await this.getAVPlayerInstance()
    // 先释放原来的资源
    await player.reset()
    // 设置播放路径
    player.url = rawFdPath
    // 播放
    player.play()
  }


  // 加载 src/main/resources/rawfile 的文件
  async playByRawSrcNew(rawFdPath: string) {
    const player = await this.getAVPlayerInstance()
    // 先更新当前播放URL（在reset之前更新，确保后续状态回调能获取到正确的URL）
    this.currentPlayingUrl = rawFdPath
    // 先释放原来的资源
    await player.reset()
    // reset后再次确保URL正确（防止reset过程中状态变化导致URL被清空）
    this.currentPlayingUrl = rawFdPath
    
    if (rawFdPath.startsWith('http://') || rawFdPath.startsWith('https://')) {
      // 设置播放路径（设置URL会自动触发initialized状态）
      player.url = rawFdPath
    }else {
      fs.accessSync(rawFdPath);
      // 打开文件获取文件描述符（fd）
      let file = fs.openSync(rawFdPath, fs.OpenMode.READ_ONLY);
      // 构造 URL（fd+偏移量+文件长度）
      let fdUrl: string = `fd://${file.fd}`;
      // 设置播放路径（设置URL会自动触发initialized状态）
      player.url = fdUrl
    }

    // 播放（会自动触发prepared -> playing状态）
    player.play()
  }

  // 停止播放
  async stop() {
    const player = await this.getAVPlayerInstance()
    this.loop = false
    // 清空当前播放URL（在stop之前清空，这样状态变化回调会收到空URL）
    this.currentPlayingUrl = ''
    // 停止播放（会触发stopped状态，状态变化回调会自动被调用）
    player.stop()
  }

  // 设置循环播放
  async setLoop(isLoop: boolean) {
    this.loop = isLoop
  }

  //播放
  async play() {
    const player = await this.getAVPlayerInstance()
    player.play()
  }

  // 暂停播放
  async pause() {
    const player = await this.getAVPlayerInstance()
    player.pause()
  }

  // 获取当前播放状态
  getCurrentState(): string {
    return this.currentState
  }

  // 判断是否正在播放
  isPlaying(): boolean {
    return this.currentState === 'playing'
  }

  // 判断是否已暂停
  isPaused(): boolean {
    return this.currentState === 'paused'
  }

  // 获取音频总时长（秒）
  getDuration(): number {
    return this.duration
  }

  // 获取当前播放位置（秒）
  getCurrentTime(): number {
    return this.currentTime
  }

  // 设置播放位置监听回调
  setTimeUpdateCallback(callback: (currentTime: number, duration: number) => void) {
    this.timeUpdateCallback = callback
  }

  //跳转到指定位置播放
  async seek(position: number) {
    const player = await this.getAVPlayerInstance()
    player.seek(position)
  }

  // 获取当前播放的URL
  getCurrentPlayingUrl(): string {
    return this.currentPlayingUrl
  }

  // 设置状态变化回调
  setStateChangeCallback(callback: (state: string, url: string) => void) {
    this.stateChangeCallback = callback
  }

  private timeUpdateCallback?: (currentTime: number, duration: number) => void
}

export const avPlayerManager = new AVPlayerManager()
