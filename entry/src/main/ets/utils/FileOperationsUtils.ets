import { ListFileOptions, fileIo as fs, fileIo, picker, fileUri } from "@kit.CoreFileKit";
import { common, Want, wantConstant } from "@kit.AbilityKit";
import { ImageTitleBean, PdfFileBean } from "../bean/TypeBean";
import { FileUtil, PreviewUtil, ToastUtil } from '@pura/harmony-utils'
import { Toast } from "./Toast";
import { BusinessError, pasteboard, request } from "@kit.BasicServicesKit";
import { buffer, util } from "@kit.ArkTS";
import { systemShare } from "@kit.ShareKit";
import bundleManager from '@ohos.bundle.bundleManager'

export class FileOperationsUtils {

  /**
   * 选择Pdf/mp3文件并保存到沙箱
   */
  static async selectPdfFileAndSaveToSandbox(name: string): Promise<PdfFileBean[]> {
    try {
      // 创建文件选择器实例
      let documentPicker = new picker.DocumentViewPicker()
      if(name == 'PDF'){
        let selectResults: string[] = await documentPicker.select({ fileSuffixFilters: ['.pdf'], maxSelectNumber: 30 });

        if (selectResults && selectResults.length > 0) {
          // 获取应用的filesDir路径
          const context = getContext() as common.UIAbilityContext
          const filesDir = context.filesDir

          let successCount = 0
          let failCount = 0

          // 使用 Promise.all 确保所有文件操作完成后再执行刷新
          const copyPromises = selectResults.map(async (selectResult) => {
            try {
              console.info(`文件URI: ${selectResult}`)
              // 从URI中提取文件名
              const fileName = FileOperationsUtils.getFileNameFromUri(selectResult)

              // 构建目标文件路径
              const destPath = `${filesDir}/${fileName}`
              console.info(`目标文件路径: ${destPath}`)
              // 目标文件uri
              const destUri = FileUtil.getUriFromPath(destPath)

              // 复制文件到目标
              await FileUtil.copy(selectResult, destUri)
              console.info(`文件复制成功: ${fileName}`)
              successCount++
            } catch (error) {
              console.error(`复制文件失败: ${error}`)
              failCount++
              Toast.show('文件复制失败')
            }
          });

          // 等待所有文件复制操作完成
          try {
            await Promise.all(copyPromises);
            // 所有文件复制成功后，刷新文件列表
            console.info(`操作完成，成功复制 ${successCount} 个文件`)
            return FileOperationsUtils.getPdfFileList()
          } catch (error) {
            // 即使有错误也尝试刷新文件列表，以显示已成功复制的文件
            console.info(`操作完成，成功复制 ${successCount} 个文件，失败 ${failCount} 个`)
            return FileOperationsUtils.getPdfFileList()
          }
        } else {
          console.info(`未选择任何文件`)
        }
      }if(name == 'ALL'){
        let selectResults: string[] = await documentPicker.select({ fileSuffixFilters: [".pdf", ".docx", ".pptx", ".xlsx", ".png", ".jpg", 'jpeg', 'webp'], maxSelectNumber: 100 });

        if (selectResults && selectResults.length > 0) {
          // 获取应用的filesDir路径
          const context = getContext() as common.UIAbilityContext
          const filesDir = context.filesDir

          let successCount = 0
          let failCount = 0

          // 使用 Promise.all 确保所有文件操作完成后再执行刷新
          const copyPromises = selectResults.map(async (selectResult) => {
            try {
              console.info(`文件URI: ${selectResult}`)
              // 从URI中提取文件名
              const fileName = FileOperationsUtils.getFileNameFromUri(selectResult)

              // 构建目标文件路径
              const destPath = `${filesDir}/添加文件/${fileName}`
              console.info(`目标文件路径: ${destPath}`)
              // 目标文件uri
              const destUri = FileUtil.getUriFromPath(destPath)

              // 复制文件到目标
              await FileUtil.copy(selectResult, destUri)
              console.info(`文件复制成功: ${fileName}`)
              successCount++
            } catch (error) {
              console.error(`复制文件失败: ${error}`)
              failCount++
              Toast.show('文件复制失败')
            }
          });

          // 等待所有文件复制操作完成
          try {
            await Promise.all(copyPromises);
            // 所有文件复制成功后，刷新文件列表
            console.info(`操作完成，成功复制 ${successCount} 个文件`)
            return FileOperationsUtils.getPdfFileList()
          } catch (error) {
            // 即使有错误也尝试刷新文件列表，以显示已成功复制的文件
            console.info(`操作完成，成功复制 ${successCount} 个文件，失败 ${failCount} 个`)
            return FileOperationsUtils.getPdfFileList()
          }
        } else {
          console.info(`未选择任何文件`)
        }
      }else if(name == 'Audio'){
        let selectResults: string[] = await documentPicker.select({ fileSuffixFilters: ['.mp3'], maxSelectNumber: 30 });

        if (selectResults && selectResults.length > 0) {
          // 获取应用的filesDir路径
          const context = getContext() as common.UIAbilityContext
          const filesDir = context.filesDir

          let successCount = 0
          let failCount = 0

          // 使用 Promise.all 确保所有文件操作完成后再执行刷新
          const copyPromises = selectResults.map(async (selectResult) => {
            try {
              console.info(`文件URI: ${selectResult}`)
              // 从URI中提取文件名
              const fileName = FileOperationsUtils.getFileNameFromUri(selectResult)

              // 构建目标文件路径
              const destPath = `${filesDir}/${fileName}`
              console.info(`目标文件路径: ${destPath}`)
              // 目标文件uri
              const destUri = FileUtil.getUriFromPath(destPath)

              // 复制文件到目标
              await FileUtil.copy(selectResult, destUri)
              console.info(`文件复制成功: ${fileName}`)
              successCount++
            } catch (error) {
              console.error(`复制文件失败: ${error}`)
              failCount++
              Toast.show('文件复制失败')
            }
          });

          // 等待所有文件复制操作完成
          try {
            await Promise.all(copyPromises);
            // 所有文件复制成功后，刷新文件列表
            console.info(`操作完成，成功复制 ${successCount} 个文件`)
            return FileOperationsUtils.getAudioFileList()
          } catch (error) {
            // 即使有错误也尝试刷新文件列表，以显示已成功复制的文件
            console.info(`操作完成，成功复制 ${successCount} 个文件，失败 ${failCount} 个`)
            return FileOperationsUtils.getAudioFileList()
          }
        } else {
          console.info(`未选择任何文件`)
        }
      }

    } catch (error) {
      const err: BusinessError = error as BusinessError
      console.error(`文件选择失败，错误码: ${err.code}, 错误信息: ${err.message}`)
      // 即使选择过程出错也尝试刷新文件列表
      console.info(`操作完成，失败`)
      return FileOperationsUtils.getAudioFileList()
    }
    // 返回更新后的PDF文件列表
    return FileOperationsUtils.getAudioFileList();
  }

  /**
   * 选择Office文件并保存到沙箱
   */
  static async selectOfficeFileAndSaveToSandbox(office: ImageTitleBean): Promise<PdfFileBean[]> {
    try {
      // 创建文件选择器实例
      let documentPicker = new picker.DocumentViewPicker()
      if(office.id == 4){
        let selectResults: string[] = await documentPicker.select({ fileSuffixFilters: ['.docx'], maxSelectNumber: 30 });
        if (selectResults && selectResults.length > 0) {
          // 获取应用的filesDir路径
          const context = getContext() as common.UIAbilityContext
          const filesDir = context.filesDir

          let successCount = 0
          let failCount = 0

          // 使用 Promise.all 确保所有文件操作完成后再执行刷新
          const copyPromises = selectResults.map(async (selectResult) => {
            try {
              console.info(`文件URI: ${selectResult}`)
              // 从URI中提取文件名
              const fileName = FileOperationsUtils.getFileNameFromUri(selectResult)

              // 构建目标文件路径
              const destPath = `${filesDir}/${fileName}`
              console.info(`目标文件路径: ${destPath}`)
              // 目标文件uri
              const destUri = FileUtil.getUriFromPath(destPath)

              // 复制文件到目标
              await FileUtil.copy(selectResult, destUri)
              console.info(`文件复制成功: ${fileName}`)
              successCount++
            } catch (error) {
              console.error(`复制文件失败: ${error}`)
              failCount++
              Toast.show('文件复制失败')
            }
          });

          // 等待所有文件复制操作完成
          try {
            await Promise.all(copyPromises);
            // 所有文件复制成功后，刷新文件列表
            console.info(`操作完成，成功复制 ${successCount} 个文件`)
            return FileOperationsUtils.getOfficeFileList(office)
          } catch (error) {
            // 即使有错误也尝试刷新文件列表，以显示已成功复制的文件
            console.info(`操作完成，成功复制 ${successCount} 个文件，失败 ${failCount} 个`)
            return FileOperationsUtils.getOfficeFileList(office)
          }
        } else {
          console.info(`未选择任何文件`)
        }
      }else if(office.id == 5){
        let selectResults: string[] = await documentPicker.select({ fileSuffixFilters: ['.xlsx'], maxSelectNumber: 30 });
        if (selectResults && selectResults.length > 0) {
          // 获取应用的filesDir路径
          const context = getContext() as common.UIAbilityContext
          const filesDir = context.filesDir

          let successCount = 0
          let failCount = 0

          // 使用 Promise.all 确保所有文件操作完成后再执行刷新
          const copyPromises = selectResults.map(async (selectResult) => {
            try {
              console.info(`文件URI: ${selectResult}`)
              // 从URI中提取文件名
              const fileName = FileOperationsUtils.getFileNameFromUri(selectResult)

              // 构建目标文件路径
              const destPath = `${filesDir}/${fileName}`
              console.info(`目标文件路径: ${destPath}`)
              // 目标文件uri
              const destUri = FileUtil.getUriFromPath(destPath)

              // 复制文件到目标
              await FileUtil.copy(selectResult, destUri)
              console.info(`文件复制成功: ${fileName}`)
              successCount++
            } catch (error) {
              console.error(`复制文件失败: ${error}`)
              failCount++
              Toast.show('文件复制失败')
            }
          });

          // 等待所有文件复制操作完成
          try {
            await Promise.all(copyPromises);
            // 所有文件复制成功后，刷新文件列表
            console.info(`操作完成，成功复制 ${successCount} 个文件`)
            return FileOperationsUtils.getOfficeFileList(office)
          } catch (error) {
            // 即使有错误也尝试刷新文件列表，以显示已成功复制的文件
            console.info(`操作完成，成功复制 ${successCount} 个文件，失败 ${failCount} 个`)
            return FileOperationsUtils.getOfficeFileList(office)
          }
        } else {
          console.info(`未选择任何文件`)
        }
      }else if(office.id == 6){
        let selectResults: string[] = await documentPicker.select({ fileSuffixFilters: ['.pptx'], maxSelectNumber: 30 });
        if (selectResults && selectResults.length > 0) {
          // 获取应用的filesDir路径
          const context = getContext() as common.UIAbilityContext
          const filesDir = context.filesDir

          let successCount = 0
          let failCount = 0

          // 使用 Promise.all 确保所有文件操作完成后再执行刷新
          const copyPromises = selectResults.map(async (selectResult) => {
            try {
              console.info(`文件URI: ${selectResult}`)
              // 从URI中提取文件名
              const fileName = FileOperationsUtils.getFileNameFromUri(selectResult)

              // 构建目标文件路径
              const destPath = `${filesDir}/${fileName}`
              console.info(`目标文件路径: ${destPath}`)
              // 目标文件uri
              const destUri = FileUtil.getUriFromPath(destPath)

              // 复制文件到目标
              await FileUtil.copy(selectResult, destUri)
              console.info(`文件复制成功: ${fileName}`)
              successCount++
            } catch (error) {
              console.error(`复制文件失败: ${error}`)
              failCount++
              Toast.show('文件复制失败')
            }
          });

          // 等待所有文件复制操作完成
          try {
            await Promise.all(copyPromises);
            // 所有文件复制成功后，刷新文件列表
            console.info(`操作完成，成功复制 ${successCount} 个文件`)
            return FileOperationsUtils.getOfficeFileList(office)
          } catch (error) {
            // 即使有错误也尝试刷新文件列表，以显示已成功复制的文件
            console.info(`操作完成，成功复制 ${successCount} 个文件，失败 ${failCount} 个`)
            return FileOperationsUtils.getOfficeFileList(office)
          }
        } else {
          console.info(`未选择任何文件`)
        }
      }

    } catch (error) {
      const err: BusinessError = error as BusinessError
      console.error(`文件选择失败，错误码: ${err.code}, 错误信息: ${err.message}`)
      // 即使选择过程出错也尝试刷新文件列表
      console.info(`操作完成，失败`)
      return FileOperationsUtils.getOfficeFileList(office)
    }
    // 返回更新后的PDF文件列表
    return FileOperationsUtils.getOfficeFileList(office)
  }

  /**
   * 从URI中提取文件名
   */
  static getFileNameFromUri(uri: string): string {
    // 使用URL解码处理可能的编码文件名
    try {
      // 分割URI并获取最后一部分作为文件名
      const parts = uri.split('/')
      const encodedFileName = parts[parts.length - 1]
      // 解码文件名以处理URL编码
      return decodeURIComponent(encodedFileName)
    } catch (error) {
      // 如果解码失败，返回原始文件名
      const parts = uri.split('/')
      return parts[parts.length - 1]
    }
  }


  /**
   * 将沙箱中Pdf文件读取成数组
   */
  static getPdfFileList(): PdfFileBean[]{
    // 获取沙箱路径
    const context = getContext() as common.UIAbilityContext;
    const downloadPath = context.filesDir

    // 创建文件过滤器
    let listFileOption: ListFileOptions = {
      recursion: false,
      listNum: 0,
      filter: {
        suffix: [".pdf"],
        fileSizeOver: 0
      }
    };
    // 获取所有文件（包括子目录中的）
    let allFiles = fs.listFileSync(downloadPath, listFileOption);

    // 强力过滤
    let filenames = allFiles.filter(name => {
      // 去除路径开头的斜杠（如果有的话）
      const cleanName = name.replace(/^\//, '');

      // 确保是 .pdf 文件（双重保险）
      return cleanName.toLowerCase().endsWith('.pdf');
    })
      .map(name => name.replace(/^\//, '')); // 清理开头的斜杠

    console.log("filenames: " + filenames);

    let PdfFileLists: PdfFileBean[] = [];
    //循环将数组filenames中的每一个元素都取出来
    for (let i = 0; i < filenames.length; i++){
      let PdfFileItem: PdfFileBean = {fileName: '', fileDate: '', fileSize: ''}
      PdfFileItem.fileName = filenames[i];
      PdfFileItem.fileDate = FileOperationsUtils.formatCustomDate(new Date(fileIo.statSync(downloadPath + '/' + filenames[i]).mtime*1000))
      PdfFileItem.fileSize = FileOperationsUtils.formatFileSize(fileIo.statSync(downloadPath + '/' + filenames[i]).size)
      //将PDFtoWordItem压进PDFtoWordList列表中
      PdfFileLists.push(PdfFileItem);
    }

    console.log("PdfFilenames: " + filenames);
    console.log("PdfFileLists: " + PdfFileLists);
    return PdfFileLists;
  }

  /**
   * 将沙箱中Office文件读取成数组
   */
  static getOfficeFileList(office: ImageTitleBean): PdfFileBean[]{
    const PdfFileLists: PdfFileBean[] = [];
    if(office.id == 4){
      // 获取沙箱路径
      const context = getContext() as common.UIAbilityContext;
      const downloadPath = context.filesDir

      // 创建文件过滤器
      let listFileOption: ListFileOptions = {
        recursion: false,
        listNum: 0,
        filter: {
          suffix: [".docx"],
          fileSizeOver: 0
        }
      };
      // 获取所有文件（包括子目录中的）
      let allFiles = fs.listFileSync(downloadPath, listFileOption);

      // 强力过滤
      let filenames = allFiles.filter(name => {
        // 去除路径开头的斜杠（如果有的话）
        const cleanName = name.replace(/^\//, '');

        // 确保是 .pdf 文件（双重保险）
        return cleanName.toLowerCase().endsWith('.docx');
      })
        .map(name => name.replace(/^\//, '')); // 清理开头的斜杠

      console.log("filenames: " + filenames);

      let PdfFileLists: PdfFileBean[] = [];
      //循环将数组filenames中的每一个元素都取出来
      for (let i = 0; i < filenames.length; i++){
        let PdfFileItem: PdfFileBean = {fileName: '', fileDate: '', fileSize: ''}
        PdfFileItem.fileName = filenames[i];
        PdfFileItem.fileDate = FileOperationsUtils.formatCustomDate(new Date(fileIo.statSync(downloadPath + '/' + filenames[i]).mtime*1000))
        PdfFileItem.fileSize = FileOperationsUtils.formatFileSize(fileIo.statSync(downloadPath + '/' + filenames[i]).size)
        //将PDFtoWordItem压进PDFtoWordList列表中
        PdfFileLists.push(PdfFileItem);
      }

      console.log("PdfFilenames: " + filenames);
      console.log("PdfFileLists: " + PdfFileLists);
      return PdfFileLists;
    }else if(office.id == 5){
      // 获取沙箱路径
      const context = getContext() as common.UIAbilityContext;
      const downloadPath = context.filesDir

      // 创建文件过滤器
      let listFileOption: ListFileOptions = {
        recursion: false,
        listNum: 0,
        filter: {
          suffix: [".xlsx"],
          fileSizeOver: 0
        }
      };
      // 获取所有文件（包括子目录中的）
      let allFiles = fs.listFileSync(downloadPath, listFileOption);

      // 强力过滤
      let filenames = allFiles.filter(name => {
        // 去除路径开头的斜杠（如果有的话）
        const cleanName = name.replace(/^\//, '');

        // 确保是 .pdf 文件（双重保险）
        return cleanName.toLowerCase().endsWith('.xlsx');
      })
        .map(name => name.replace(/^\//, '')); // 清理开头的斜杠

      console.log("filenames: " + filenames);

      let PdfFileLists: PdfFileBean[] = [];
      //循环将数组filenames中的每一个元素都取出来
      for (let i = 0; i < filenames.length; i++){
        let PdfFileItem: PdfFileBean = {fileName: '', fileDate: '', fileSize: ''}
        PdfFileItem.fileName = filenames[i];
        PdfFileItem.fileDate = FileOperationsUtils.formatCustomDate(new Date(fileIo.statSync(downloadPath + '/' + filenames[i]).mtime*1000))
        PdfFileItem.fileSize = FileOperationsUtils.formatFileSize(fileIo.statSync(downloadPath + '/' + filenames[i]).size)
        //将PDFtoWordItem压进PDFtoWordList列表中
        PdfFileLists.push(PdfFileItem);
      }

      console.log("PdfFilenames: " + filenames);
      console.log("PdfFileLists: " + PdfFileLists);
      return PdfFileLists;
    }else if(office.id == 6){
      // 获取沙箱路径
      const context = getContext() as common.UIAbilityContext;
      const downloadPath = context.filesDir

      // 创建文件过滤器
      let listFileOption: ListFileOptions = {
        recursion: false,
        listNum: 0,
        filter: {
          suffix: [".pptx"],
          fileSizeOver: 0
        }
      };
      // 获取所有文件（包括子目录中的）
      let allFiles = fs.listFileSync(downloadPath, listFileOption);

      // 强力过滤
      let filenames = allFiles.filter(name => {
        // 去除路径开头的斜杠（如果有的话）
        const cleanName = name.replace(/^\//, '');

        // 确保是 .pdf 文件（双重保险）
        return cleanName.toLowerCase().endsWith('.pptx');
      })
        .map(name => name.replace(/^\//, '')); // 清理开头的斜杠

      console.log("filenames: " + filenames);

      let PdfFileLists: PdfFileBean[] = [];
      //循环将数组filenames中的每一个元素都取出来
      for (let i = 0; i < filenames.length; i++){
        let PdfFileItem: PdfFileBean = {fileName: '', fileDate: '', fileSize: ''}
        PdfFileItem.fileName = filenames[i];
        PdfFileItem.fileDate = FileOperationsUtils.formatCustomDate(new Date(fileIo.statSync(downloadPath + '/' + filenames[i]).mtime*1000))
        PdfFileItem.fileSize = FileOperationsUtils.formatFileSize(fileIo.statSync(downloadPath + '/' + filenames[i]).size)
        //将PDFtoWordItem压进PDFtoWordList列表中
        PdfFileLists.push(PdfFileItem);
      }

      console.log("PdfFilenames: " + filenames);
      console.log("PdfFileLists: " + PdfFileLists);
      return PdfFileLists;
    }
    return PdfFileLists;
  }

  /**
   * 将沙箱中.mp3文件读取成数组
   */
  static getAudioFileList(): PdfFileBean[]{
    // 获取沙箱路径
    const context = getContext() as common.UIAbilityContext;
    const downloadPath = context.filesDir

    // 创建文件过滤器
    let listFileOption: ListFileOptions = {
      recursion: false,
      listNum: 0,
      filter: {
        suffix: [".mp3"],
        fileSizeOver: 0
      }
    };
    // 获取所有文件（包括子目录中的）
    let allFiles = fs.listFileSync(downloadPath, listFileOption);

    // 强力过滤
    let filenames = allFiles.filter(name => {
      // 去除路径开头的斜杠（如果有的话）
      const cleanName = name.replace(/^\//, '');

      // 确保是 .pdf 文件（双重保险）
      return cleanName.toLowerCase().endsWith('.mp3');
    })
      .map(name => name.replace(/^\//, '')); // 清理开头的斜杠

    console.log("filenames: " + filenames);

    let PdfFileLists: PdfFileBean[] = [];
    //循环将数组filenames中的每一个元素都取出来
    for (let i = 0; i < filenames.length; i++){
      let PdfFileItem: PdfFileBean = {fileName: '', fileDate: '', fileSize: ''}
      PdfFileItem.fileName = filenames[i];
      PdfFileItem.fileDate = FileOperationsUtils.formatCustomDate(new Date(fileIo.statSync(downloadPath + '/' + filenames[i]).mtime*1000))
      PdfFileItem.fileSize = FileOperationsUtils.formatFileSize(fileIo.statSync(downloadPath + '/' + filenames[i]).size)
      //将PDFtoWordItem压进PDFtoWordList列表中
      PdfFileLists.push(PdfFileItem);
    }

    console.log("PdfFilenames: " + filenames);
    console.log("PdfFileLists: " + PdfFileLists);
    return PdfFileLists;
  }

  /**
   * 自定义时间格式
   */
  static formatCustomDate(date: Date): string {
    const year = date.getFullYear();
    const month = (date.getMonth() + 1).toString().padStart(2, '0'); // 月份需要+1并补零
    const day = date.getDate().toString().padStart(2, '0');
    const hours = date.getHours().toString().padStart(2, '0');
    const minutes = date.getMinutes().toString().padStart(2, '0');
    const seconds = date.getSeconds().toString().padStart(2, '0');

    return `${year}-${month}-${day} ${hours}:${minutes}:${seconds}`;
  }


  /**
   * 支持KB,MB,GB三种格式大小
   */
  static formatFileSize(bytes: number): string {
    const units = ['KB', 'MB', 'GB'];
    let size = bytes / 1024;
    let unitIndex = 0;

    while (size >= 1024 && unitIndex < units.length-1) {
      size /= 1024;
      unitIndex++;
    }
    return `${size.toFixed(2)} ${units[unitIndex]}`;
  }


  /**
   * 预览文件(沙箱file中的文件)
   */
  static filePreview(item: PdfFileBean){
    // 获取应用的filesDir路径
    const context = getContext() as common.UIAbilityContext
    const filesDir = context.filesDir
    const filePath: string = filesDir + '/' + item.fileName
    //沙箱路径转uri
    const fileUri = FileUtil.getUriFromPath(filePath)
    //预览沙箱文件
    PreviewUtil.openPreviewEasy(fileUri)
  }

  /**
   * 将原来的downloadAndSaveFile方法替换为以下代码
   */
  static downloadAndSaveFile(fileUrl: string, fileName: string, fileType: string, fileBackType: string): Promise<void> {
    return new Promise((resolve, reject) => {
      const context = getContext() as common.UIAbilityContext;
      const downloadPath = context.filesDir

      // 创建目录用来保存转换后的历史文件
      let dirPath = downloadPath + '/标准扫描王'
      fileIo.mkdir(dirPath)

      const filePath: string = dirPath + '/' + fileName.replace(`${fileType}`, `${fileBackType}`)

      try {
        request.downloadFile(context, {
          url: `${fileUrl}`,
          filePath: `${filePath}`
        }).then((downloadTask: request.DownloadTask) => {
          downloadTask.on('complete', () => {
            console.info('download complete');
            let file = fs.openSync(dirPath + '/' + fileName.replace(`${fileType}`, `${fileBackType}`), fs.OpenMode.READ_WRITE);
            let arrayBuffer = new ArrayBuffer(4096);
            let readLen = fs.readSync(file.fd, arrayBuffer);
            let buf = buffer.from(arrayBuffer, 0, readLen)
            console.info(`The content of file: ${buf.toString()}`);
            fs.closeSync(file);
            resolve(); // 下载完成，resolve Promise
          })

          let progressCallback = (receivedSize: number, totalSize: number) => {
            console.info("download 已经下载大小:" + receivedSize + " 文件总大小:" + totalSize);
            if(receivedSize==totalSize){
              console.log("download 文件下载成功")
            }
          };
          downloadTask.on('progress', progressCallback);

          let failCallback = (err: number) => {
            console.error(`download Failed to download the task. Code: ${err}`);
            reject(new Error(`下载失败，错误代码: ${err}`)); // 下载失败，reject Promise
          };
          downloadTask.on('fail', failCallback);

        }).catch((err: string) => {
          console.error(`Invoke downloadTask failed, code is ${err}, message is ${err}`);
          reject(new Error(`下载任务失败: ${err}`));
        });
      } catch (error) {
        console.error(`Invoke downloadFile failed, code is ${error}, message is ${error}`);
        // Toast.show("文件下载已经存在")
        reject(error);
      }
    });
  }


  /**
   * 通用文件分享方法
   */
  static shareDocument(Path: string) {
    // 将沙箱路径转换为uri
    let uri = fileUri.getUriFromPath(Path);

    // 根据文件扩展名确定UTI
    let uti = 'public.file'; // 默认通用文件类型
    const fileName = Path.toLowerCase();

    if (fileName.endsWith('.pdf')) {
      uti = 'com.adobe.pdf';
    } else if (fileName.endsWith('.docx')) {
      uti = 'org.openxmlformats.wordprocessingml.document';
    } else if (fileName.endsWith('.doc')) {
      uti = 'com.microsoft.word.doc';
    } else if (fileName.endsWith('.xlsx')) {
      uti = 'org.openxmlformats.spreadsheetml.sheet';
    } else if (fileName.endsWith('.xls')) {
      uti = 'com.microsoft.excel.xls';
    } else if (fileName.endsWith('.pptx')) {
      uti = 'org.openxmlformats.presentationml.presentation';
    } else if (fileName.endsWith('.ppt')) {
      uti = 'com.microsoft.powerpoint.ppt';
    }

    let shareData: systemShare.SharedData = new systemShare.SharedData({
      utd: uti,
      uri: uri,
      title: '',
      description: '',
    });

    // 进行分享面板显示
    let controller: systemShare.ShareController = new systemShare.ShareController(shareData);
    const context = getContext() as common.UIAbilityContext;
    controller.show(context, {
      selectionMode: systemShare.SelectionMode.BATCH,
      previewMode: systemShare.SharePreviewMode.DETAIL,
    }).then(() => {
      console.info('ShareController show success.');
    }).catch((error: BusinessError) => {
      console.error(`ShareController show error. code: ${error.code}, message: ${error.message}`);
    });
  }

  /**
   * 获取文件的MIME类型
   */
  static getMimeType(fileName: string): string {
    const lowerFileName = fileName.toLowerCase();
    
    if (lowerFileName.endsWith('.pdf')) {
      return 'application/pdf';
    } else if (lowerFileName.endsWith('.docx')) {
      return 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
    } else if (lowerFileName.endsWith('.doc')) {
      return 'application/msword';
    } else if (lowerFileName.endsWith('.xlsx')) {
      return 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';
    } else if (lowerFileName.endsWith('.xls')) {
      return 'application/vnd.ms-excel';
    } else if (lowerFileName.endsWith('.pptx')) {
      return 'application/vnd.openxmlformats-officedocument.presentationml.presentation';
    } else if (lowerFileName.endsWith('.ppt')) {
      return 'application/vnd.ms-powerpoint';
    } else if (lowerFileName.endsWith('.txt')) {
      return 'text/plain';
    } else if (lowerFileName.endsWith('.jpg') || lowerFileName.endsWith('.jpeg')) {
      return 'image/jpeg';
    } else if (lowerFileName.endsWith('.png')) {
      return 'image/png';
    }
    return 'application/octet-stream';
  }

  /**
   * 用其他软件打开文件
   * 直接尝试用WPS打开，如果失败则提示下载
   */
  static openFileWithOtherApp(Path: string) {
    try {
      // 将沙箱路径转换为uri
      let uri = fileUri.getUriFromPath(Path);
      
      // 获取MIME类型
      let mimeType = FileOperationsUtils.getMimeType(Path);

      // 构造Want对象，显式指定WPS（先尝试国际版）
      let want: Want = {
        bundleName: 'cn.wps.moffice_eng',
        action: 'ohos.want.action.viewData',
        uri: uri,
        type: mimeType,
        flags: wantConstant.Flags.FLAG_AUTH_READ_URI_PERMISSION
      };

      const context = getContext() as common.UIAbilityContext;
      context.startAbility(want).then(() => {
        console.info('用WPS打开文件成功（国际版）');
      }).catch((error: BusinessError) => {
        console.error(`用WPS打开失败（国际版）: ${error.code}, ${error.message}`);
        
        // 如果国际版失败，尝试国内版
        want.bundleName = 'cn.wps.moffice';
        context.startAbility(want).then(() => {
          console.info('用WPS打开文件成功（国内版）');
        }).catch((err: BusinessError) => {
          console.error(`用WPS打开失败（国内版）: ${err.code}, ${err.message}`);
          
          // 两个版本都失败了，说明WPS未安装，提示下载
          AlertDialog.show({
            title: '提示',
            message: 'WPS Office未安装，是否前往下载？',
            autoCancel: true,
            alignment: DialogAlignment.Center,
            primaryButton: {
              value: '取消',
              action: () => {
                console.info('用户取消下载');
              }
            },
            secondaryButton: {
              value: '去下载',
              action: () => {
                // 打开应用市场
                FileOperationsUtils.openAppStore();
              }
            }
          });
        });
      });
    } catch (error) {
      console.error(`打开文件异常: ${error}`);
      Toast.show('打开文件失败');
    }
  }

  /**
   * 打开应用市场下载WPS
   */
  static openAppStore() {
    try {
      const context = getContext() as common.UIAbilityContext;
      let want: Want = {
        action: 'ohos.want.action.viewData',
        uri: 'market://details?id=cn.wps.moffice_eng',
      };
      
      context.startAbility(want).then(() => {
        console.info('打开应用市场成功');
      }).catch((error: BusinessError) => {
        console.error(`打开应用市场失败. code: ${error.code}, message: ${error.message}`);
        Toast.show('无法打开应用市场');
      });
    } catch (error) {
      console.error(`打开应用市场异常: ${error}`);
      Toast.show('无法打开应用市场');
    }
  }

  // 访问转换后的文件
  static gitList(Path: string): PdfFileBean[]{
    let PDFtoWordList: PdfFileBean[] = [];
    try{
      let listFileOption: ListFileOptions = {
        recursion: true,
        listNum: 0,
        filter: {
          suffix: [".pdf", ".docx", ".pptx", ".xlsx", ".png", ".jpg", ".jpeg",'.xls'],
          fileSizeOver: 0
        }
      };
      let filenames = fs.listFileSync(Path, listFileOption).map(name => name.replace(/^\//, ''));  //去除文件路径中开头的斜杠

      let PDFtoWordLists: PdfFileBean[] = [];
      //循环将数组filenames中的每一个元素都取出来
      for (let i = 0; i < filenames.length; i++){
        let PDFtoWordItems: PdfFileBean = {fileName: '', fileDate: '', fileSize: ''}
        PDFtoWordItems.fileName = filenames[i];
        PDFtoWordItems.fileDate = FileOperationsUtils.formatCustomDate(new Date(fileIo.statSync(Path + '/' + filenames[i]).mtime*1000))
        PDFtoWordItems.fileSize = FileOperationsUtils.formatFileSize(fileIo.statSync(Path + '/' + filenames[i]).size)
        //将PDFtoWordItem压进PDFtoWordList列表中
        PDFtoWordLists.push(PDFtoWordItems);
      }

      return PDFtoWordLists;

    }catch (error) {
      const err: BusinessError = error as BusinessError
      console.info(`操作完成，发生错误`)
    }
    return PDFtoWordList;
  }

  /**
   * 适用于新生成的文件(以时间戳自定义文件名)
   * 显示系统保存对话框
   * @param sourcePath  : 文件路径
   * @param newFileNamePrefix  : 新文件名前缀
   */
  static showSystemSaveDialog(sourcePath: string, newFileNamePrefix: string) {
    try {
      const context = getContext() as common.UIAbilityContext;
      let documentPicker = new picker.DocumentViewPicker(context);

      // 生成默认文件名
      const fileName = `${newFileNamePrefix}_${new Date().getTime()}.jpg`;

      let documentSaveOptions = new picker.DocumentSaveOptions();
      documentSaveOptions.newFileNames = [fileName];

      documentPicker.save(documentSaveOptions).then((documentSaveResult: string[]) => {
        console.info('系统保存对话框成功，保存路径:', JSON.stringify(documentSaveResult));
        if (documentSaveResult.length !== 0) {
          documentSaveResult.forEach((path: string) => {
            FileOperationsUtils.copyFile(sourcePath, path);
          });
          Toast.show('保存成功');
        }
      }).catch((err: BusinessError) => {
        console.error('系统保存对话框失败:', JSON.stringify(err));
        if (err.code !== 13900042) { // 用户取消操作的错误码
          Toast.show('保存失败');
        }
      });

    } catch (error) {
      console.error('显示系统保存对话框异常:', JSON.stringify(error));
      Toast.show('保存失败');
    }
  }

  /**
   * 选择文件路径并保存文件
   * @param newFileName
   * @param sourcePath
   */
  static saveToFile(context: Context, newFileName: string, sourcePath: string) {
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
          FileOperationsUtils.copyFile(sourcePath, path);
        })
        ToastUtil.showShort('保存成功')
      }
    }).catch((err: BusinessError) => {
      console.debug('saveToFile:DocumentViewPicker.save failed with err: ' + JSON.stringify(err));
    });
  }

  /**
   * 将源文件sourceUri复制到目标路径destinationPath
   * @param sourceUri
   * @param destinationPath
   */
  static copyFile(sourceUri: string, destinationPath: string) {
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

  /**
   * 将base64数据保存为文件
   */
  static async saveBase64ToFile(base64Data: string): Promise<string | null> {
    try {
      // 处理base64数据，去除前缀
      let cleanBase64 = base64Data;
      if (base64Data.startsWith('data:image')) {
        const base64Index = base64Data.indexOf(',');
        if (base64Index !== -1) {
          cleanBase64 = base64Data.substring(base64Index + 1);
        }
      }

      // 使用Base64Helper解码
      const base64Helper = new util.Base64Helper();
      const uint8Array = base64Helper.decodeSync(cleanBase64);

      // 获取沙箱路径
      const context = getContext() as common.UIAbilityContext;
      const filesDir = context.filesDir;
      const fileName = `shared_image_${Date.now()}.jpg`;
      const filePath = `${filesDir}/${fileName}`;

      // 将数据写入文件
      const file = fileIo.openSync(filePath, fileIo.OpenMode.READ_WRITE | fileIo.OpenMode.CREATE);
      const arrayBuffer = uint8Array.buffer.slice(uint8Array.byteOffset, uint8Array.byteOffset + uint8Array.byteLength);
      fileIo.writeSync(file.fd, arrayBuffer);
      fileIo.closeSync(file);

      console.info('图片文件保存成功:', filePath);
      return filePath;

    } catch (error) {
      console.error('保存base64图片失败:', JSON.stringify(error));
      return null;
    }
  }

  /**
   * 批量保存多个图片到手机本地
   * @param context 上下文
   * @param imagePaths 图片路径数组
   * @param baseFileName 基础文件名（不包含扩展名）
   */
  static async saveMultipleImagesToLocal(context: Context, imagePaths: string[], baseFileName: string): Promise<void> {
    try {
      if (!imagePaths || imagePaths.length === 0) {
        console.warn('没有图片需要保存');
        return;
      }

      // 创建文件选择器
      let documentPicker = new picker.DocumentViewPicker(context);
      
      // 生成文件名数组
      let fileNames: string[] = [];
      for (let i = 0; i < imagePaths.length; i++) {
        // 从路径中提取原始文件名，如果没有则生成
        let fileName = '';
        try {
          const pathParts = imagePaths[i].split('/');
          const originalFileName = pathParts[pathParts.length - 1];
          if (originalFileName && originalFileName.includes('.')) {
            // 直接使用原始文件名（已经包含了序号）
            fileName = originalFileName;
          } else {
            fileName = `${baseFileName}_${i + 1}.jpg`;
          }
        } catch (error) {
          fileName = `${baseFileName}_${i + 1}.jpg`;
        }
        fileNames.push(fileName);
      }

      // 设置保存选项
      let documentSaveOptions = new picker.DocumentSaveOptions();
      documentSaveOptions.newFileNames = fileNames;

      // 执行保存操作
      const documentSaveResult: string[] = await documentPicker.save(documentSaveOptions);
      
      if (documentSaveResult && documentSaveResult.length > 0) {
        console.info('开始批量保存图片，源文件数量:', imagePaths.length, '目标路径数量:', documentSaveResult.length);
        
        // 批量复制文件
        const copyPromises = documentSaveResult.map(async (destinationPath: string, index: number) => {
          if (index < imagePaths.length) {
            try {
              await FileOperationsUtils.copyFileAsync(imagePaths[index], destinationPath);
              console.info(`图片 ${index + 1} 保存成功: ${destinationPath}`);
            } catch (error) {
              console.error(`图片 ${index + 1} 保存失败:`, error);
              throw new Error(String(error));
            }
          }
        });

        // 等待所有文件复制完成
        await Promise.all(copyPromises);
        
        ToastUtil.showShort(`成功保存 ${documentSaveResult.length} 张图片`);
        console.info('批量保存图片完成');
      } else {
        console.warn('用户取消了保存操作');
      }
    } catch (error) {
      console.error('批量保存图片失败:', error);
      ToastUtil.showShort('保存失败，请重试');
      throw new Error(String(error));
    }
  }

  /**
   * 异步复制文件
   * @param sourcePath 源文件路径
   * @param destinationPath 目标文件路径
   */
  static async copyFileAsync(sourcePath: string, destinationPath: string): Promise<void> {
    return new Promise((resolve, reject) => {
      let sourceFile: fs.File | null = null;
      let destFile: fs.File | null = null;

      try {
        sourceFile = fs.openSync(sourcePath, fs.OpenMode.READ_ONLY);
        destFile = fs.openSync(destinationPath, fs.OpenMode.READ_WRITE | fs.OpenMode.CREATE);
        fs.copyFileSync(sourceFile.fd, destFile.fd);
        resolve();
      } catch (err) {
        console.error(`复制文件失败：${err.message}`);
        reject(err);
      } finally {
        if (sourceFile) {
          fs.closeSync(sourceFile);
        }
        if (destFile) {
          fs.closeSync(destFile);
        }
      }
    });
  }


  // 其他方法
  /**
   * 获取此刻年月日时分秒信息 格式类似'20250416_102534'
   * @returns util.format('%s%s%s_%s%s%s', YEAR, MONTH, DAY, HOURS, MINUTES, SECONDS)
   */
  static getCurrentDateTime(): string {
    const NOW = new Date();

    const YEAR = NOW.getFullYear();
    const MONTH = String(NOW.getMonth() + 1).padStart(2, '0'); // 月份从0开始，所以加1
    const DAY = String(NOW.getDate()).padStart(2, '0');
    const HOURS = String(NOW.getHours()).padStart(2, '0');
    const MINUTES = String(NOW.getMinutes()).padStart(2, '0');
    const SECONDS = String(NOW.getSeconds()).padStart(2, '0');

    return util.format('%s%s%s_%s%s%s', YEAR, MONTH, DAY, HOURS, MINUTES, SECONDS);
  }


  // 复制文本
  static copyText(text: string) {
    const pasteboardData = pasteboard.createData(pasteboard.MIMETYPE_TEXT_PLAIN, text)
    const systemPasteboard = pasteboard.getSystemPasteboard()
    systemPasteboard.setData(pasteboardData) // 将数据放入剪切板
    systemPasteboard.getData().then((data) => {
      if (data) {
        Toast.show(`复制成功${text}`)
      }else {
        Toast.show('复制失败')
      }
    })
  }

  // 获取版本信息
  static async about(): Promise<string> {
    // 获取应用版本名称
    try {
      const bundleInfo = await bundleManager.getBundleInfoForSelf(bundleManager.BundleFlag.GET_BUNDLE_INFO_WITH_APPLICATION)
      const version = bundleInfo.versionName
      return `版本: ${version}`
    } catch (error) {
      console.error('Failed to get version name: ' + JSON.stringify(error))
      return '版本: 未知'
    }
  }

  // 打开反馈页面
  static openFeedbackUrl(){
    try {
      // 使用系统默认浏览器打开反馈页面
      let want: Want = {
        action: "ohos.want.action.viewData",
        entities: ["entity.system.browsable"],
        uri: "https://beian.miit.gov.cn/#/home"
      }
      let context = getContext() as common.UIAbilityContext
      context.startAbility(want)
    } catch (error) {
      console.error("Failed to open feedback URL: " + JSON.stringify(error))
    }
  }

}