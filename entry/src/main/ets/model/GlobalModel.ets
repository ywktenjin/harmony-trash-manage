import { AppStorageV2 } from "@kit.ArkUI";
import { FileInfo } from "../bean/TypeBean";
import { PreferencesUtil } from "@pura/harmony-utils";

@ObservedV2
export default class GlobalModel {
  // 用户协议标记
  @Trace isUserAgreement: boolean = false

  // 模拟登录标记
  @Trace isMockLogin: boolean = true

  // 以什么方式进入相册页面(0: 文件处理  1: 识别和扫描  2: 格式转换)
  @Trace enterAlbumType: number = 0

  // 图片最终状态管理
  @Trace ImageUris: Array<string> = new Array<string>()

  // 图片识别个体
  @Trace PrePhotoUri: string = ''

  // 当前这次选择的图片（独立于全局状态）
  @Trace selectedImageUris: Array<string> = new Array<string>()

  // 当前预览的图片索引
  @Trace currentPreviewIndex: number = 0

  //  百度token(会过期),每次进入识别页面都请求一次(普通识别)
  @Trace BaiduToken: string = ''

  //  百度token(会过期),每次进入识别页面都请求一次(图像识别)
  @Trace BaiduImgToken: string = ''

  //  设置全局变量，标志不是图库选择进入识别
  @Trace isFromGallery: boolean = false

  //  识别base64
  @Trace photoBase64: string = ''

  // 身份证照片的base64
  @Trace concatenatedIdCardPhoto: string = ''

  // 身份证两张照片的base64（正面和背面）
  @Trace idCardPhotos: Array<string> = new Array<string>()

  // 文件列表管理
  @Trace fileList: Array<FileInfo> = new Array<FileInfo>()
  @Trace recycleBinList: Array<FileInfo> = new Array<FileInfo>()

  // 当前编辑的文件ID
  @Trace currentEditFileId: string = ''


  // 文件处理相关


  // 保存文件列表到Preferences
  saveFileList(): void {
    PreferencesUtil.putSync('FileListData', this.fileList)
  }

  // 保存回收站列表到Preferences
  saveRecycleBinList(): void {
    PreferencesUtil.putSync('RecycleBinData', this.recycleBinList)
  }

  // 从Preferences加载文件列表
  loadFileList(): void {
    const savedFileList = PreferencesUtil.getSync('FileListData', []) as Array<FileInfo>
    this.fileList = savedFileList ? savedFileList : []
  }

  // 从Preferences加载回收站列表
  loadRecycleBinList(): void {
    const savedRecycleList = PreferencesUtil.getSync('RecycleBinData', []) as Array<FileInfo>
    this.recycleBinList = savedRecycleList ? savedRecycleList : []
  }

  // 添加文件并保存
  addFile(file: FileInfo): void {
    this.fileList.unshift(file)
    this.saveFileList()
  }

  // 更新文件并保存
  updateFile(updatedFile: FileInfo): void {
    const index = this.fileList.findIndex(file => file.id === updatedFile.id)
    if (index !== -1) {
      this.fileList[index] = updatedFile
      this.saveFileList()
    }
  }

  // 删除文件并保存
  deleteFile(fileId: string): void {
    this.fileList = this.fileList.filter(file => file.id !== fileId)
    this.saveFileList()
  }

  private cloneFileInfo(source: FileInfo): FileInfo {
    let target: FileInfo = {
      id: source.id,
      name: source.name,
      content: source.content,
      createTime: source.createTime,
      updateTime: source.updateTime,
      scanType: source.scanType,
      recognitionResult: source.recognitionResult
    }
    if (source.sandboxPath !== undefined) {
      target.sandboxPath = source.sandboxPath
    }
    if (source.photoBase64 !== undefined) {
      target.photoBase64 = source.photoBase64
    }
    if (source.imageRecognitionStyle !== undefined) {
      target.imageRecognitionStyle = source.imageRecognitionStyle
    }
    if (source.thumbnailUri !== undefined) {
      target.thumbnailUri = source.thumbnailUri
    }
    if (source.deletedTime !== undefined) {
      target.deletedTime = source.deletedTime
    }
    return target
  }

  // 将文件移动到回收站
  moveFileToRecycle(fileId: string): void {
    const index = this.fileList.findIndex(fileItem => fileItem.id === fileId)
    if (index === -1) {
      return
    }

    const removedFile: FileInfo = this.cloneFileInfo(this.fileList[index])
    removedFile.deletedTime = new Date().toISOString()

    this.fileList.splice(index, 1)
    this.saveFileList()

    this.recycleBinList.unshift(removedFile)
    this.saveRecycleBinList()
  }

  // 从回收站恢复文件
  restoreFileFromRecycle(fileId: string): void {
    const index = this.recycleBinList.findIndex(fileItem => fileItem.id === fileId)
    if (index === -1) {
      return
    }

    const restored: FileInfo = this.cloneFileInfo(this.recycleBinList[index])
    restored.deletedTime = undefined

    this.recycleBinList.splice(index, 1)
    this.saveRecycleBinList()

    this.fileList.unshift(restored)
    this.saveFileList()
  }

  // 从回收站彻底删除文件
  deleteFromRecycle(fileId: string): void {
    this.recycleBinList = this.recycleBinList.filter(fileItem => fileItem.id !== fileId)
    this.saveRecycleBinList()
  }

  clearRecycleBin(): void {
    this.recycleBinList = []
    this.saveRecycleBinList()
  }
}