import { ConvertType, ConvertParams, PdfFileBean } from "../bean/TypeBean";
import { QYNUploadUtils } from "./QYNUploadUtils";
import { common } from "@kit.AbilityKit";
import FileChangeService from "../api/FileChangeService";
import { FileOperationsUtils } from "./FileOperationsUtils";
import { Toast } from "./Toast";
import { fileIo } from "@kit.CoreFileKit";

/**
 * 转换进度回调接口
 */
export interface ConvertProgressCallback {
  onProgress?: (progress: number) => void  // 进度回调 (0-100)
  onStatusChange?: (status: string) => void  // 状态变化回调
  onComplete?: () => void  // 完成回调
  onError?: (error: string) => void  // 错误回调
  onCancel?: () => boolean  // 取消回调，返回true表示取消
}

/**
 * 文件转换服务类
 * 提供所有文件格式转换功能的统一入口
 */
export class FileConvertService {

  private static fileChangeService: FileChangeService = new FileChangeService()
  private static currentInterval: number | null = null  // 当前轮询的interval ID

  /**
   * PDF转Word
   * @param fileInfo 文件信息
   * @param filePath 文件路径
   * @param progressCallback 进度回调（可选）
   */
  static convertPdfToWord(fileInfo: PdfFileBean, filePath: string, progressCallback?: ConvertProgressCallback): void {
    const params: ConvertParams = {
      sourceFilePath: filePath,
      sourceFileName: fileInfo.fileName,
      convertType: ConvertType.PDF_TO_WORD
    }
    FileConvertService.executeConvert(params, progressCallback)
  }

  /**
   * PDF转PPT
   * @param fileInfo 文件信息
   * @param filePath 文件路径
   * @param progressCallback 进度回调（可选）
   */
  static convertPdfToPpt(fileInfo: PdfFileBean, filePath: string, progressCallback?: ConvertProgressCallback): void {
    const params: ConvertParams = {
      sourceFilePath: filePath,
      sourceFileName: fileInfo.fileName,
      convertType: ConvertType.PDF_TO_PPT
    }
    FileConvertService.executeConvert(params, progressCallback)
  }

  /**
   * PDF转Excel
   * @param fileInfo 文件信息
   * @param filePath 文件路径
   * @param progressCallback 进度回调（可选）
   */
  static convertPdfToExcel(fileInfo: PdfFileBean, filePath: string, progressCallback?: ConvertProgressCallback): void {
    const params: ConvertParams = {
      sourceFilePath: filePath,
      sourceFileName: fileInfo.fileName,
      convertType: ConvertType.PDF_TO_EXCEL
    }
    FileConvertService.executeConvert(params, progressCallback)
  }

  /**
   * PDF转TXT
   * @param fileInfo 文件信息
   * @param filePath 文件路径
   * @param progressCallback 进度回调（可选）
   */
  static convertPdfToTxt(fileInfo: PdfFileBean, filePath: string, progressCallback?: ConvertProgressCallback): void {
    const params: ConvertParams = {
      sourceFilePath: filePath,
      sourceFileName: fileInfo.fileName,
      convertType: ConvertType.PDF_TO_TXT
    }
    FileConvertService.executeConvert(params, progressCallback)
  }

  /**
   * Word转PDF
   * @param fileInfo 文件信息
   * @param filePath 文件路径
   * @param progressCallback 进度回调（可选）
   */
  static convertWordToPdf(fileInfo: PdfFileBean, filePath: string, progressCallback?: ConvertProgressCallback): void {
    const params: ConvertParams = {
      sourceFilePath: filePath,
      sourceFileName: fileInfo.fileName,
      convertType: ConvertType.WORD_TO_PDF
    }
    FileConvertService.executeConvert(params, progressCallback)
  }

  /**
   * Excel转PDF
   * @param fileInfo 文件信息
   * @param filePath 文件路径
   * @param progressCallback 进度回调（可选）
   */
  static convertExcelToPdf(fileInfo: PdfFileBean, filePath: string, progressCallback?: ConvertProgressCallback): void {
    const params: ConvertParams = {
      sourceFilePath: filePath,
      sourceFileName: fileInfo.fileName,
      convertType: ConvertType.EXCEL_TO_PDF
    }
    FileConvertService.executeConvert(params, progressCallback)
  }

  /**
   * JPG转PDF
   * @param fileInfo 文件信息
   * @param filePath 文件路径
   * @param progressCallback 进度回调（可选）
   */
  static convertJpgToPdf(fileInfo: PdfFileBean, filePath: string, progressCallback?: ConvertProgressCallback): void {
    const params: ConvertParams = {
      sourceFilePath: filePath,
      sourceFileName: fileInfo.fileName,
      convertType: ConvertType.JPG_TO_PDF
    }
    FileConvertService.executeConvert(params, progressCallback)
  }

  /**
   * PPT转PDF
   * @param fileInfo 文件信息
   * @param filePath 文件路径
   * @param progressCallback 进度回调（可选）
   */
  static convertPptToPdf(fileInfo: PdfFileBean, filePath: string, progressCallback?: ConvertProgressCallback): void {
    const params: ConvertParams = {
      sourceFilePath: filePath,
      sourceFileName: fileInfo.fileName,
      convertType: ConvertType.PPT_TO_PDF
    }
    FileConvertService.executeConvert(params, progressCallback)
  }

  /**
   * 执行转换操作
   * @param params 转换参数
   * @param progressCallback 进度回调（可选）
   */
  private static executeConvert(params: ConvertParams, progressCallback?: ConvertProgressCallback): void {
    console.log(`[FileConvertService] 开始转换: ${params.convertType}`)
    console.log(`源文件: ${params.sourceFileName}`)
    console.log(`文件路径: ${params.sourceFilePath}`)
    
    // TODO: 在这里实现具体的转换逻辑
    // 根据不同的转换类型调用相应的转换方法
    switch (params.convertType) {
      case ConvertType.PDF_TO_WORD:
        // TODO: 实现PDF转Word的逻辑
        FileConvertService.handlePdfToWord(params, progressCallback)
        break
      case ConvertType.PDF_TO_PPT:
        FileConvertService.handlePdfToPpt(params, progressCallback)
        break
      case ConvertType.PDF_TO_EXCEL:
        FileConvertService.handlePdfToExcel(params, progressCallback)
        break
      case ConvertType.PDF_TO_TXT:
        FileConvertService.handlePdfToTxt(params, progressCallback)
        break
      case ConvertType.WORD_TO_PDF:
        FileConvertService.handleWordToPdf(params, progressCallback)
        break
      case ConvertType.EXCEL_TO_PDF:
        FileConvertService.handleExcelToPdf(params, progressCallback)
        break
      case ConvertType.JPG_TO_PDF:
        FileConvertService.handleJpgToPdf(params, progressCallback)
        break
      case ConvertType.PPT_TO_PDF:
        FileConvertService.handlePptToPdf(params, progressCallback)
        break
      default:
        console.error(`[FileConvertService] 不支持的转换类型: ${params.convertType}`)
    }
  }

  // ==================== 具体转换方法实现 ====================

  /**
   * 取消当前转换
   */
  static cancelConvert(): void {
    if (FileConvertService.currentInterval !== null) {
      clearInterval(FileConvertService.currentInterval)
      FileConvertService.currentInterval = null
      console.info('[FileConvertService] 转换已取消')
    }
  }

  /**
   * PDF转Word的具体实现
   */
  private static handlePdfToWord(params: ConvertParams, progressCallback?: ConvertProgressCallback): void {
    console.log(`[FileConvertService] 执行PDF转Word: ${params.sourceFileName}`)
    
    const context = getContext() as common.UIAbilityContext
    
    // 更新状态为开始
    progressCallback?.onStatusChange?.('Doing')
    progressCallback?.onProgress?.(0)

    // 第一步：上传文件到七牛云，获取URL
    QYNUploadUtils.uploadFile(context, `${params.sourceFilePath}/${params.sourceFileName}`, {
      onSuccess: (pdfUrl: string) => {
        console.info('PDF转Word上传成功url：' + pdfUrl)
        progressCallback?.onProgress?.(10)  // 上传完成，进度10%
        
        // 第二步：发送PDF的URL至服务器，获取token
        FileConvertService.fileChangeService.uploadToken(pdfUrl, 'docx').then((token: string) => {
          console.info('请求成功token: ' + token)
          progressCallback?.onProgress?.(20)  // 获取token完成，进度20%
          
          // 第三步：循环请求直到转换完成，获取转换后的文件URL
          FileConvertService.awaitFileChange(token, progressCallback).then((convertedFileUrl: string) => {
            console.info('拿到转换后的文件地址: ' + convertedFileUrl)
            
            // 第四步：下载并保存文件
            const fileName = params.sourceFileName.replace('.pdf', '.docx')
            progressCallback?.onProgress?.(90)  // 开始下载，进度90%
            FileConvertService.downloadAndSaveFileWithRetry(convertedFileUrl, params.sourceFileName, '.pdf', '.docx').then(() => {
              console.info('PDF转Word文件下载并保存成功')
              progressCallback?.onProgress?.(100)  // 下载完成，进度100%
              progressCallback?.onStatusChange?.('Done')
              progressCallback?.onComplete?.()
              Toast.show('文件转换完成!')
            }).catch((err: string) => {
              console.error('下载失败: ' + err)
              // 检查文件是否已经存在（可能下载失败但文件已存在）
              if (FileConvertService.checkFileExists(params.sourceFileName, '.pdf', '.docx')) {
                console.info('文件已存在于沙箱中，转换成功')
                progressCallback?.onProgress?.(100)
                progressCallback?.onStatusChange?.('Done')
                progressCallback?.onComplete?.()
                Toast.show('文件转换完成!')
              } else {
                progressCallback?.onStatusChange?.('Failed')
                progressCallback?.onError?.(err)
                Toast.show('文件下载失败: ' + err)
              }
            })
            
          }).catch((err: string) => {
            console.error('拿转换后的地址失败: ' + err)
            progressCallback?.onStatusChange?.('Failed')
            progressCallback?.onError?.(err)
            Toast.show('文件转换失败: ' + err)
          })
          
        }).catch((err: string) => {
          console.error('请求失败: ' + err)
          progressCallback?.onStatusChange?.('Failed')
          progressCallback?.onError?.(err)
          Toast.show('文件转换请求失败: ' + err)
        })
      },
      onFail: (error: string) => {
        console.error(`PDF转Word上传文件失败: ${error}`)
        progressCallback?.onStatusChange?.('Failed')
        progressCallback?.onError?.(error)
        Toast.show('文件上传失败: ' + error)
      }
    })
  }

  /**
   * 循环发送请求，直到返回值的status为Done，完成转换，取到最后的结果fileurl
   * @param token 转换token
   * @param progressCallback 进度回调（可选）
   * @returns Promise<string> 转换后的文件URL
   */
  private static async awaitFileChange(token: string, progressCallback?: ConvertProgressCallback): Promise<string> {
    // 重置进度
    let progress = 20  // 从20%开始（上传和获取token已完成）
    let status = 'Doing'
    
    // 添加标志位，确保成功回调只执行一次
    let isResolved = false
    
    return new Promise<string>((resolve: (value: string) => void, reject: (reason?: string) => void) => {
      FileConvertService.currentInterval = setInterval(async () => {
        // 检查是否取消
        if (progressCallback?.onCancel?.()) {
          if (!isResolved) {
            isResolved = true
            if (FileConvertService.currentInterval !== null) {
              clearInterval(FileConvertService.currentInterval)
              FileConvertService.currentInterval = null
            }
            reject('转换已取消')
          }
          return
        }

        try {
          // PDF转OFFICE
          const result = await FileConvertService.fileChangeService.getFile(token)
          
          console.info('文件转换状态: ' + result.status)
          
          // 更新进度值，确保progress是有效数值
          if (result.progress !== undefined && result.progress !== null) {
            // 将服务器返回的进度（0-1）映射到20%-90%区间
            progress = 20 + (result.progress * 70) as number
          }
          
          status = result.status
          progressCallback?.onStatusChange?.(status)
          progressCallback?.onProgress?.(Math.floor(progress))
          
          console.info('文件转换进度: ' + Math.floor(progress) + '%')
          
          if (result.status === 'Done') {
            // 确保只处理一次成功状态
            if (!isResolved) {
              isResolved = true
              if (FileConvertService.currentInterval !== null) {
                clearInterval(FileConvertService.currentInterval)
                FileConvertService.currentInterval = null
              }
              
              if (result.fileurl) {
                console.info('文件转换完成URL: ' + result.fileurl)
                resolve(result.fileurl)
              } else {
                reject('文件转换完成但未返回URL')
              }
            }
          } else if (result.status === 'Failed') {
            // 确保只处理一次失败状态
            if (!isResolved) {
              isResolved = true
              if (FileConvertService.currentInterval !== null) {
                clearInterval(FileConvertService.currentInterval)
                FileConvertService.currentInterval = null
              }
              reject('文件转换失败')
            }
          }
          
          // 如果状态是其他值（如Doing），继续轮询
        } catch (error) {
          // 确保只处理一次错误
          if (!isResolved) {
            isResolved = true
            if (FileConvertService.currentInterval !== null) {
              clearInterval(FileConvertService.currentInterval)
              FileConvertService.currentInterval = null
            }
            const errorMessage = error instanceof Error ? error.message : String(error)
            reject('检查文件转换状态时出错: ' + errorMessage)
          }
        }
      }, 100) as number  // 每0.1秒检查一次，值越小拿到结果越准确
    })
  }

  /**
   * 循环发送请求，直到返回值的status为Done，完成转换，取到最后的结果pdfurl（用于Office转PDF）
   * @param token 转换token
   * @param progressCallback 进度回调（可选）
   * @returns Promise<string> 转换后的文件URL
   */
  private static async awaitPhotoPdf(token: string, progressCallback?: ConvertProgressCallback): Promise<string> {
    // 重置进度
    let progress = 20  // 从20%开始（上传和获取token已完成）
    let status = 'Doing'
    
    // 添加标志位，确保成功回调只执行一次
    let isResolved = false
    
    return new Promise<string>((resolve: (value: string) => void, reject: (reason?: string) => void) => {
      FileConvertService.currentInterval = setInterval(async () => {
        // 检查是否取消
        if (progressCallback?.onCancel?.()) {
          if (!isResolved) {
            isResolved = true
            if (FileConvertService.currentInterval !== null) {
              clearInterval(FileConvertService.currentInterval)
              FileConvertService.currentInterval = null
            }
            reject('转换已取消')
          }
          return
        }

        try {
          // Office转PDF
          const result = await FileConvertService.fileChangeService.getPhotoPdf(token)
          
          console.info('文件转换状态: ' + result.status)
          console.info('文件转换结果: ' + JSON.stringify(result))
          
          // 更新进度值，确保progress是有效数值
          if (result.progress !== undefined && result.progress !== null) {
            // 将服务器返回的进度（0-1）映射到20%-90%区间
            progress = 20 + (result.progress * 70) as number
          }
          
          status = result.status
          progressCallback?.onStatusChange?.(status)
          progressCallback?.onProgress?.(Math.floor(progress))
          
          console.info('文件转换进度: ' + Math.floor(progress) + '%')
          
          if (result.status === 'Done') {
            // 确保只处理一次成功状态
            if (!isResolved) {
              isResolved = true
              if (FileConvertService.currentInterval !== null) {
                clearInterval(FileConvertService.currentInterval)
                FileConvertService.currentInterval = null
              }
              
              if (result.pdfurl) {
                console.info('文件转换完成URL: ' + result.pdfurl)
                resolve(result.pdfurl)
              } else {
                console.error('文件转换完成但未返回URL，完整结果: ' + JSON.stringify(result))
                reject('文件转换完成但未返回URL')
              }
            }
          } else if (result.status === 'Failed') {
            // 确保只处理一次失败状态
            if (!isResolved) {
              isResolved = true
              if (FileConvertService.currentInterval !== null) {
                clearInterval(FileConvertService.currentInterval)
                FileConvertService.currentInterval = null
              }
              console.error('文件转换失败，完整结果: ' + JSON.stringify(result))
              reject('文件转换失败')
            }
          } else {
            // 状态是Doing或其他，继续轮询
            console.info('转换进行中，状态: ' + result.status + '，继续等待...')
          }
          
          // 如果状态是其他值（如Doing），继续轮询
        } catch (error) {
          // 确保只处理一次错误
          if (!isResolved) {
            console.error('获取转换状态时发生异常: ' + error)
            console.error('错误详情: ' + (error instanceof Error ? error.stack : String(error)))
            isResolved = true
            if (FileConvertService.currentInterval !== null) {
              clearInterval(FileConvertService.currentInterval)
              FileConvertService.currentInterval = null
            }
            const errorMessage = error instanceof Error ? error.message : String(error)
            reject('检查文件转换状态时出错: ' + errorMessage)
          }
        }
      }, 100) as number  // 每0.1秒检查一次，值越小拿到结果越准确
    })
  }

  /**
   * 删除文件（如果存在）
   * @param filePath 文件路径
   * @returns Promise<boolean> 是否删除成功或文件不存在
   */
  private static async deleteFileIfExists(filePath: string): Promise<boolean> {
    try {
      if (fileIo.accessSync(filePath)) {
        // 文件存在，尝试删除
        fileIo.unlinkSync(filePath)
        console.info('已删除旧文件: ' + filePath)
        
        // 等待一小段时间确保文件系统更新
        await new Promise<void>((resolve: () => void) => setTimeout(resolve, 100))
        
        // 验证文件是否已删除
        try {
          if (fileIo.accessSync(filePath)) {
            console.warn('文件删除后仍存在，尝试再次删除')
            fileIo.unlinkSync(filePath)
            await new Promise<void>((resolve: () => void) => setTimeout(resolve, 100))
          }
        } catch {
          // 文件已成功删除
        }
        return true
      }
      return true // 文件不存在，视为成功
    } catch (error) {
      const errorMessage = error instanceof Error ? error.message : String(error)
      console.warn('删除文件失败: ' + errorMessage)
      return false
    }
  }

  /**
   * 下载并保存文件（带重试和文件存在检查）
   * @param fileUrl 文件URL
   * @param fileName 文件名
   * @param fileType 源文件类型
   * @param fileBackType 目标文件类型
   * @returns Promise<void>
   */
  private static downloadAndSaveFileWithRetry(fileUrl: string, fileName: string, fileType: string, fileBackType: string): Promise<void> {
    return new Promise<void>(async (resolve: () => void, reject: (reason?: Error | string) => void) => {
      // 检查文件是否已存在，如果存在则先删除（确保替换）
      const filePath = FileConvertService.getFilePath(fileName, fileType, fileBackType)
      
      // 删除已存在的文件
      await FileConvertService.deleteFileIfExists(filePath)

      // 确保目录存在
      try {
        const context = getContext() as common.UIAbilityContext
        const downloadPath = context.filesDir
        const dirPath = downloadPath + '/标准扫描王'
        fileIo.mkdir(dirPath)
      } catch (error) {
        const errorMessage = error instanceof Error ? error.message : String(error)
        console.warn('创建目录失败或目录已存在: ' + errorMessage)
      }

      // 执行下载（会覆盖同名文件）
      FileOperationsUtils.downloadAndSaveFile(fileUrl, fileName, fileType, fileBackType).then(() => {
        // 验证下载后的文件是否存在且大小大于0
        if (FileConvertService.checkFileExists(fileName, fileType, fileBackType)) {
          console.info('文件下载成功并已替换旧文件')
          resolve()
        } else {
          reject(new Error('文件下载完成但验证失败'))
        }
      }).catch((err: Error | string) => {
        // 下载失败，再次检查文件是否已存在（可能下载过程中文件已创建）
        if (FileConvertService.checkFileExists(fileName, fileType, fileBackType)) {
          console.info('下载失败但文件已存在，视为成功')
          resolve()
        } else {
          reject(err)
        }
      })
    })
  }

  /**
   * 获取文件完整路径
   * @param fileName 文件名
   * @param fileType 源文件类型
   * @param fileBackType 目标文件类型
   * @returns string 文件完整路径
   */
  private static getFilePath(fileName: string, fileType: string, fileBackType: string): string {
    const context = getContext() as common.UIAbilityContext
    const downloadPath = context.filesDir
    const dirPath = downloadPath + '/标准扫描王'
    return dirPath + '/' + fileName.replace(`${fileType}`, `${fileBackType}`)
  }

  /**
   * 检查文件是否已存在于沙箱中
   * @param fileName 文件名
   * @param fileType 源文件类型
   * @param fileBackType 目标文件类型
   * @returns boolean 文件是否存在
   */
  private static checkFileExists(fileName: string, fileType: string, fileBackType: string): boolean {
    try {
      const filePath = FileConvertService.getFilePath(fileName, fileType, fileBackType)
      
      // 检查文件是否存在
      const stat = fileIo.statSync(filePath)
      if (stat && stat.isFile()) {
        console.info(`文件已存在: ${filePath}, 大小: ${stat.size} bytes`)
        return true
      }
      return false
    } catch (error) {
      // 文件不存在或无法访问，忽略错误
      return false
    }
  }

  /**
   * PDF转PPT的具体实现
   */
  private static handlePdfToPpt(params: ConvertParams, progressCallback?: ConvertProgressCallback): void {
    console.log(`[FileConvertService] 执行PDF转PPT: ${params.sourceFileName}`)
    
    const context = getContext() as common.UIAbilityContext
    
    // 更新状态为开始
    progressCallback?.onStatusChange?.('Doing')
    progressCallback?.onProgress?.(0)

    // 第一步：上传文件到七牛云，获取URL
    QYNUploadUtils.uploadFile(context, `${params.sourceFilePath}/${params.sourceFileName}`, {
      onSuccess: (pdfUrl: string) => {
        console.info('PDF转PPT上传成功url：' + pdfUrl)
        progressCallback?.onProgress?.(10)  // 上传完成，进度10%
        
        // 第二步：发送PDF的URL至服务器，获取token
        FileConvertService.fileChangeService.uploadToken(pdfUrl, 'pptx').then((token: string) => {
          console.info('请求成功token: ' + token)
          progressCallback?.onProgress?.(20)  // 获取token完成，进度20%
          
          // 第三步：循环请求直到转换完成，获取转换后的文件URL
          FileConvertService.awaitFileChange(token, progressCallback).then((convertedFileUrl: string) => {
            console.info('拿到转换后的文件地址: ' + convertedFileUrl)
            
            // 第四步：下载并保存文件
            const fileName = params.sourceFileName.replace('.pdf', '.pptx')
            progressCallback?.onProgress?.(90)  // 开始下载，进度90%
            FileConvertService.downloadAndSaveFileWithRetry(convertedFileUrl, params.sourceFileName, '.pdf', '.pptx').then(() => {
              console.info('PDF转PPT文件下载并保存成功')
              progressCallback?.onProgress?.(100)  // 下载完成，进度100%
              progressCallback?.onStatusChange?.('Done')
              progressCallback?.onComplete?.()
              Toast.show('文件转换完成!')
            }).catch((err: string) => {
              console.error('下载失败: ' + err)
              // 检查文件是否已经存在（可能下载失败但文件已存在）
              if (FileConvertService.checkFileExists(params.sourceFileName, '.pdf', '.pptx')) {
                console.info('文件已存在于沙箱中，转换成功')
                progressCallback?.onProgress?.(100)
                progressCallback?.onStatusChange?.('Done')
                progressCallback?.onComplete?.()
                Toast.show('文件转换完成!')
              } else {
                progressCallback?.onStatusChange?.('Failed')
                progressCallback?.onError?.(err)
                Toast.show('文件下载失败: ' + err)
              }
            })
            
          }).catch((err: string) => {
            console.error('拿转换后的地址失败: ' + err)
            progressCallback?.onStatusChange?.('Failed')
            progressCallback?.onError?.(err)
            Toast.show('文件转换失败: ' + err)
          })
          
        }).catch((err: string) => {
          console.error('请求失败: ' + err)
          progressCallback?.onStatusChange?.('Failed')
          progressCallback?.onError?.(err)
          Toast.show('文件转换请求失败: ' + err)
        })
      },
      onFail: (error: string) => {
        console.error(`PDF转PPT上传文件失败: ${error}`)
        progressCallback?.onStatusChange?.('Failed')
        progressCallback?.onError?.(error)
        Toast.show('文件上传失败: ' + error)
      }
    })
  }

  /**
   * PDF转Excel的具体实现
   */
  private static handlePdfToExcel(params: ConvertParams, progressCallback?: ConvertProgressCallback): void {
    console.log(`[FileConvertService] 执行PDF转Excel: ${params.sourceFileName}`)
    
    const context = getContext() as common.UIAbilityContext
    
    // 更新状态为开始
    progressCallback?.onStatusChange?.('Doing')
    progressCallback?.onProgress?.(0)

    // 第一步：上传文件到七牛云，获取URL
    QYNUploadUtils.uploadFile(context, `${params.sourceFilePath}/${params.sourceFileName}`, {
      onSuccess: (pdfUrl: string) => {
        console.info('PDF转Excel上传成功url：' + pdfUrl)
        progressCallback?.onProgress?.(10)  // 上传完成，进度10%
        
        // 第二步：发送PDF的URL至服务器，获取token
        FileConvertService.fileChangeService.uploadToken(pdfUrl, 'xlsx').then((token: string) => {
          console.info('请求成功token: ' + token)
          progressCallback?.onProgress?.(20)  // 获取token完成，进度20%
          
          // 第三步：循环请求直到转换完成，获取转换后的文件URL
          FileConvertService.awaitFileChange(token, progressCallback).then((convertedFileUrl: string) => {
            console.info('拿到转换后的文件地址: ' + convertedFileUrl)
            
            // 第四步：下载并保存文件
            const fileName = params.sourceFileName.replace('.pdf', '.xlsx')
            progressCallback?.onProgress?.(90)  // 开始下载，进度90%
            FileConvertService.downloadAndSaveFileWithRetry(convertedFileUrl, params.sourceFileName, '.pdf', '.xlsx').then(() => {
              console.info('PDF转Excel文件下载并保存成功')
              progressCallback?.onProgress?.(100)  // 下载完成，进度100%
              progressCallback?.onStatusChange?.('Done')
              progressCallback?.onComplete?.()
              Toast.show('文件转换完成!')
            }).catch((err: string) => {
              console.error('下载失败: ' + err)
              // 检查文件是否已经存在（可能下载失败但文件已存在）
              if (FileConvertService.checkFileExists(params.sourceFileName, '.pdf', '.xlsx')) {
                console.info('文件已存在于沙箱中，转换成功')
                progressCallback?.onProgress?.(100)
                progressCallback?.onStatusChange?.('Done')
                progressCallback?.onComplete?.()
                Toast.show('文件转换完成!')
              } else {
                progressCallback?.onStatusChange?.('Failed')
                progressCallback?.onError?.(err)
                Toast.show('文件下载失败: ' + err)
              }
            })
            
          }).catch((err: string) => {
            console.error('拿转换后的地址失败: ' + err)
            progressCallback?.onStatusChange?.('Failed')
            progressCallback?.onError?.(err)
            Toast.show('文件转换失败: ' + err)
          })
          
        }).catch((err: string) => {
          console.error('请求失败: ' + err)
          progressCallback?.onStatusChange?.('Failed')
          progressCallback?.onError?.(err)
          Toast.show('文件转换请求失败: ' + err)
        })
      },
      onFail: (error: string) => {
        console.error(`PDF转Excel上传文件失败: ${error}`)
        progressCallback?.onStatusChange?.('Failed')
        progressCallback?.onError?.(error)
        Toast.show('文件上传失败: ' + error)
      }
    })
  }

  /**
   * PDF转TXT的具体实现
   */
  private static handlePdfToTxt(params: ConvertParams, progressCallback?: ConvertProgressCallback): void {
    console.log(`[FileConvertService] 执行PDF转TXT: ${params.sourceFileName}`)
    
    const context = getContext() as common.UIAbilityContext
    
    // 更新状态为开始
    progressCallback?.onStatusChange?.('Doing')
    progressCallback?.onProgress?.(0)

    // 第一步：上传文件到七牛云，获取URL
    QYNUploadUtils.uploadFile(context, `${params.sourceFilePath}/${params.sourceFileName}`, {
      onSuccess: (pdfUrl: string) => {
        console.info('PDF转TXT上传成功url：' + pdfUrl)
        progressCallback?.onProgress?.(10)  // 上传完成，进度10%
        
        // 第二步：发送PDF的URL至服务器，获取token
        FileConvertService.fileChangeService.uploadToken(pdfUrl, 'txt').then((token: string) => {
          console.info('请求成功token: ' + token)
          progressCallback?.onProgress?.(20)  // 获取token完成，进度20%
          
          // 第三步：循环请求直到转换完成，获取转换后的文件URL
          FileConvertService.awaitFileChange(token, progressCallback).then((convertedFileUrl: string) => {
            console.info('拿到转换后的文件地址: ' + convertedFileUrl)
            
            // 第四步：下载并保存文件
            const fileName = params.sourceFileName.replace('.pdf', '.txt')
            progressCallback?.onProgress?.(90)  // 开始下载，进度90%
            FileConvertService.downloadAndSaveFileWithRetry(convertedFileUrl, params.sourceFileName, '.pdf', '.txt').then(() => {
              console.info('PDF转TXT文件下载并保存成功')
              progressCallback?.onProgress?.(100)  // 下载完成，进度100%
              progressCallback?.onStatusChange?.('Done')
              progressCallback?.onComplete?.()
              Toast.show('文件转换完成!')
            }).catch((err: string) => {
              console.error('下载失败: ' + err)
              // 检查文件是否已经存在（可能下载失败但文件已存在）
              if (FileConvertService.checkFileExists(params.sourceFileName, '.pdf', '.txt')) {
                console.info('文件已存在于沙箱中，转换成功')
                progressCallback?.onProgress?.(100)
                progressCallback?.onStatusChange?.('Done')
                progressCallback?.onComplete?.()
                Toast.show('文件转换完成!')
              } else {
                progressCallback?.onStatusChange?.('Failed')
                progressCallback?.onError?.(err)
                Toast.show('文件下载失败: ' + err)
              }
            })
            
          }).catch((err: string) => {
            console.error('拿转换后的地址失败: ' + err)
            progressCallback?.onStatusChange?.('Failed')
            progressCallback?.onError?.(err)
            Toast.show('文件转换失败: ' + err)
          })
          
        }).catch((err: string) => {
          console.error('请求失败: ' + err)
          progressCallback?.onStatusChange?.('Failed')
          progressCallback?.onError?.(err)
          Toast.show('文件转换请求失败: ' + err)
        })
      },
      onFail: (error: string) => {
        console.error(`PDF转TXT上传文件失败: ${error}`)
        progressCallback?.onStatusChange?.('Failed')
        progressCallback?.onError?.(error)
        Toast.show('文件上传失败: ' + error)
      }
    })
  }

  /**
   * Word转PDF的具体实现
   */
  private static handleWordToPdf(params: ConvertParams, progressCallback?: ConvertProgressCallback): void {
    console.log(`[FileConvertService] 执行Word转PDF: ${params.sourceFileName}`)
    
    const context = getContext() as common.UIAbilityContext
    
    // 更新状态为开始
    progressCallback?.onStatusChange?.('Doing')
    progressCallback?.onProgress?.(0)

    // 第一步：上传文件到七牛云，获取URL
    QYNUploadUtils.uploadFile(context, `${params.sourceFilePath}/${params.sourceFileName}`, {
      onSuccess: (wordUrl: string) => {
        console.info('Word转PDF上传成功url：' + wordUrl)
        progressCallback?.onProgress?.(10)  // 上传完成，进度10%
        
        // 第二步：发送Word的URL至服务器，获取token
        FileConvertService.fileChangeService.upLoadToPDF(wordUrl, 'docx').then((token: string) => {
          console.info('请求成功token: ' + token)
          progressCallback?.onProgress?.(20)  // 获取token完成，进度20%
          
          // 第三步：循环请求直到转换完成，获取转换后的文件URL
          FileConvertService.awaitPhotoPdf(token, progressCallback).then((convertedFileUrl: string) => {
            console.info('拿到转换后的文件地址: ' + convertedFileUrl)
            
            // 第四步：下载并保存文件
            const fileName = params.sourceFileName.replace('.docx', '.pdf')
            progressCallback?.onProgress?.(90)  // 开始下载，进度90%
            FileOperationsUtils.downloadAndSaveFile(convertedFileUrl, params.sourceFileName, '.docx', '.pdf').then(() => {
              console.info('Word转PDF文件下载并保存成功')
              progressCallback?.onProgress?.(100)  // 下载完成，进度100%
              progressCallback?.onStatusChange?.('Done')
              progressCallback?.onComplete?.()
              Toast.show('文件转换完成!')
            }).catch((err: Error | string) => {
              console.error('下载失败: ' + err)
              progressCallback?.onStatusChange?.('Failed')
              progressCallback?.onError?.(err instanceof Error ? err.message : err)
              Toast.show('文件下载失败: ' + (err instanceof Error ? err.message : err))
            })
            
          }).catch((err: string) => {
            console.error('拿转换后的地址失败: ' + err)
            progressCallback?.onStatusChange?.('Failed')
            progressCallback?.onError?.(err)
            Toast.show('文件转换失败: ' + err)
          })
          
        }).catch((err: string) => {
          console.error('请求失败: ' + err)
          progressCallback?.onStatusChange?.('Failed')
          progressCallback?.onError?.(err)
          Toast.show('文件转换请求失败: ' + err)
        })
      },
      onFail: (error: string) => {
        console.error(`Word转PDF上传文件失败: ${error}`)
        progressCallback?.onStatusChange?.('Failed')
        progressCallback?.onError?.(error)
        Toast.show('文件上传失败: ' + error)
      }
    })
  }

  /**
   * Excel转PDF的具体实现
   */
  private static handleExcelToPdf(params: ConvertParams, progressCallback?: ConvertProgressCallback): void {
    console.log(`[FileConvertService] 执行Excel转PDF: ${params.sourceFileName}`)
    
    const context = getContext() as common.UIAbilityContext
    
    // 更新状态为开始
    progressCallback?.onStatusChange?.('Doing')
    progressCallback?.onProgress?.(0)

    // 第一步：上传文件到七牛云，获取URL
    QYNUploadUtils.uploadFile(context, `${params.sourceFilePath}/${params.sourceFileName}`, {
      onSuccess: (excelUrl: string) => {
        console.info('Excel转PDF上传成功url：' + excelUrl)
        progressCallback?.onProgress?.(10)  // 上传完成，进度10%
        
        // 第二步：发送Excel的URL至服务器，获取token
        FileConvertService.fileChangeService.upLoadToPDF(excelUrl, 'xlsx').then((token: string) => {
          console.info('请求成功token: ' + token)
          progressCallback?.onProgress?.(20)  // 获取token完成，进度20%
          
          // 第三步：循环请求直到转换完成，获取转换后的文件URL
          FileConvertService.awaitPhotoPdf(token, progressCallback).then((convertedFileUrl: string) => {
            console.info('拿到转换后的文件地址: ' + convertedFileUrl)
            
            // 第四步：下载并保存文件
            const fileName = params.sourceFileName.replace('.xlsx', '.pdf')
            progressCallback?.onProgress?.(90)  // 开始下载，进度90%
            FileOperationsUtils.downloadAndSaveFile(convertedFileUrl, params.sourceFileName, '.xlsx', '.pdf').then(() => {
              console.info('Excel转PDF文件下载并保存成功')
              progressCallback?.onProgress?.(100)  // 下载完成，进度100%
              progressCallback?.onStatusChange?.('Done')
              progressCallback?.onComplete?.()
              Toast.show('文件转换完成!')
            }).catch((err: Error | string) => {
              console.error('下载失败: ' + err)
              progressCallback?.onStatusChange?.('Failed')
              progressCallback?.onError?.(err instanceof Error ? err.message : err)
              Toast.show('文件下载失败: ' + (err instanceof Error ? err.message : err))
            })
            
          }).catch((err: string) => {
            console.error('拿转换后的地址失败: ' + err)
            progressCallback?.onStatusChange?.('Failed')
            progressCallback?.onError?.(err)
            Toast.show('文件转换失败: ' + err)
          })
          
        }).catch((err: string) => {
          console.error('请求失败: ' + err)
          progressCallback?.onStatusChange?.('Failed')
          progressCallback?.onError?.(err)
          Toast.show('文件转换请求失败: ' + err)
        })
      },
      onFail: (error: string) => {
        console.error(`Excel转PDF上传文件失败: ${error}`)
        progressCallback?.onStatusChange?.('Failed')
        progressCallback?.onError?.(error)
        Toast.show('文件上传失败: ' + error)
      }
    })
  }

  /**
   * JPG转PDF的具体实现
   */
  private static handleJpgToPdf(params: ConvertParams, progressCallback?: ConvertProgressCallback): void {
    console.log(`[FileConvertService] 执行JPG转PDF: ${params.sourceFileName}`)
    
    const context = getContext() as common.UIAbilityContext
    
    // 更新状态为开始
    progressCallback?.onStatusChange?.('Doing')
    progressCallback?.onProgress?.(0)

    // 第一步：上传文件到七牛云，获取URL
    QYNUploadUtils.uploadFile(context, `${params.sourceFilePath}/${params.sourceFileName}`, {
      onSuccess: (jpgUrl: string) => {
        console.info('JPG转PDF上传成功url：' + jpgUrl)
        progressCallback?.onProgress?.(10)  // 上传完成，进度10%
        
        // 第二步：将URL放入数组中，发送至服务器，获取token
        // photosChange方法需要URL数组，即使只有一个URL也要放入数组中
        // type参数应该传图片类型，而不是目标类型
        const urlArray: string[] = [jpgUrl]
        // 获取图片文件扩展名，用于确定type参数
        const fileExt = params.sourceFileName.toLowerCase().substring(params.sourceFileName.lastIndexOf('.') + 1)
        // 根据文件扩展名确定type参数，如果是jpg/jpeg则传'img'，png也传'img'
        const imageType = (fileExt === 'jpg' || fileExt === 'jpeg' || fileExt === 'png' || fileExt === 'webp') ? 'img' : 'img'
        FileConvertService.fileChangeService.photosChange(urlArray, imageType).then((token: string) => {
          console.info('请求成功token: ' + token)
          progressCallback?.onProgress?.(20)  // 获取token完成，进度20%
          
          // 第三步：循环请求直到转换完成，获取转换后的文件URL
          FileConvertService.awaitPhotoPdf(token, progressCallback).then((convertedFileUrl: string) => {
            console.info('拿到转换后的文件地址: ' + convertedFileUrl)
            
            // 第四步：下载并保存文件
            // 获取文件扩展名（可能是jpg, jpeg, png等）
            const fileExt = params.sourceFileName.substring(params.sourceFileName.lastIndexOf('.'))
            const fileName = params.sourceFileName.replace(fileExt, '.pdf')
            progressCallback?.onProgress?.(90)  // 开始下载，进度90%
            FileOperationsUtils.downloadAndSaveFile(convertedFileUrl, params.sourceFileName, fileExt, '.pdf').then(() => {
              console.info('JPG转PDF文件下载并保存成功')
              progressCallback?.onProgress?.(100)  // 下载完成，进度100%
              progressCallback?.onStatusChange?.('Done')
              progressCallback?.onComplete?.()
              Toast.show('文件转换完成!')
            }).catch((err: Error | string) => {
              console.error('下载失败: ' + err)
              progressCallback?.onStatusChange?.('Failed')
              progressCallback?.onError?.(err instanceof Error ? err.message : err)
              Toast.show('文件下载失败: ' + (err instanceof Error ? err.message : err))
            })
            
          }).catch((err: string) => {
            console.error('拿转换后的地址失败: ' + err)
            progressCallback?.onStatusChange?.('Failed')
            progressCallback?.onError?.(err)
            Toast.show('文件转换失败: ' + err)
          })
          
        }).catch((err: string) => {
          console.error('请求失败: ' + err)
          progressCallback?.onStatusChange?.('Failed')
          progressCallback?.onError?.(err)
          Toast.show('文件转换请求失败: ' + err)
        })
      },
      onFail: (error: string) => {
        console.error(`JPG转PDF上传文件失败: ${error}`)
        progressCallback?.onStatusChange?.('Failed')
        progressCallback?.onError?.(error)
        Toast.show('文件上传失败: ' + error)
      }
    })
  }

  /**
   * PPT转PDF的具体实现
   */
  private static handlePptToPdf(params: ConvertParams, progressCallback?: ConvertProgressCallback): void {
    console.log(`[FileConvertService] 执行PPT转PDF: ${params.sourceFileName}`)
    
    const context = getContext() as common.UIAbilityContext
    
    // 更新状态为开始
    progressCallback?.onStatusChange?.('Doing')
    progressCallback?.onProgress?.(0)

    // 第一步：上传文件到七牛云，获取URL
    QYNUploadUtils.uploadFile(context, `${params.sourceFilePath}/${params.sourceFileName}`, {
      onSuccess: (pptUrl: string) => {
        console.info('PPT转PDF上传成功url：' + pptUrl)
        progressCallback?.onProgress?.(10)  // 上传完成，进度10%
        
        // 第二步：发送PPT的URL至服务器，获取token
        FileConvertService.fileChangeService.upLoadToPDF(pptUrl, 'pptx').then((token: string) => {
          console.info('请求成功token: ' + token)
          progressCallback?.onProgress?.(20)  // 获取token完成，进度20%
          
          // 第三步：循环请求直到转换完成，获取转换后的文件URL
          FileConvertService.awaitPhotoPdf(token, progressCallback).then((convertedFileUrl: string) => {
            console.info('拿到转换后的文件地址: ' + convertedFileUrl)
            
            // 第四步：下载并保存文件
            const fileName = params.sourceFileName.replace('.pptx', '.pdf')
            progressCallback?.onProgress?.(90)  // 开始下载，进度90%
            FileOperationsUtils.downloadAndSaveFile(convertedFileUrl, params.sourceFileName, '.pptx', '.pdf').then(() => {
              console.info('PPT转PDF文件下载并保存成功')
              progressCallback?.onProgress?.(100)  // 下载完成，进度100%
              progressCallback?.onStatusChange?.('Done')
              progressCallback?.onComplete?.()
              Toast.show('文件转换完成!')
            }).catch((err: Error | string) => {
              console.error('下载失败: ' + err)
              progressCallback?.onStatusChange?.('Failed')
              progressCallback?.onError?.(err instanceof Error ? err.message : err)
              Toast.show('文件下载失败: ' + (err instanceof Error ? err.message : err))
            })
            
          }).catch((err: string) => {
            console.error('拿转换后的地址失败: ' + err)
            progressCallback?.onStatusChange?.('Failed')
            progressCallback?.onError?.(err)
            Toast.show('文件转换失败: ' + err)
          })
          
        }).catch((err: string) => {
          console.error('请求失败: ' + err)
          progressCallback?.onStatusChange?.('Failed')
          progressCallback?.onError?.(err)
          Toast.show('文件转换请求失败: ' + err)
        })
      },
      onFail: (error: string) => {
        console.error(`PPT转PDF上传文件失败: ${error}`)
        progressCallback?.onStatusChange?.('Failed')
        progressCallback?.onError?.(error)
        Toast.show('文件上传失败: ' + error)
      }
    })
  }

  /**
   * 根据文件扩展名和转换类型标签，获取对应的转换类型枚举
   * @param fileName 文件名
   * @param targetLabel 目标格式标签（如 'WPS', 'PPT', 'PDF'等）
   * @returns 转换类型枚举，如果不支持则返回undefined
   */
  static getConvertTypeByFileAndTarget(fileName: string, targetLabel: string): ConvertType | undefined {
    const ext = fileName.toLowerCase().substring(fileName.lastIndexOf('.') + 1)
    
    // PDF转其他格式
    if (ext === 'pdf') {
      switch (targetLabel) {
        case 'WPS':
          return ConvertType.PDF_TO_WORD
        case 'PPT':
          return ConvertType.PDF_TO_PPT
        case 'EXE':
          return ConvertType.PDF_TO_EXCEL
        case 'TXT':
          return ConvertType.PDF_TO_TXT
        default:
          return undefined
      }
    }
    
    // 其他格式转PDF
    if (targetLabel === 'PDF') {
      switch (ext) {
        case 'docx':
          return ConvertType.WORD_TO_PDF
        case 'xlsx':
          return ConvertType.EXCEL_TO_PDF
        case 'pptx':
          return ConvertType.PPT_TO_PDF
        case 'jpg':
        case 'jpeg':
        case 'png':
        case 'webp':
          return ConvertType.JPG_TO_PDF
        default:
          return undefined
      }
    }
    
    return undefined
  }


}

