import { image } from "@kit.ImageKit";
import { faceDetector, subjectSegmentation } from "@kit.CoreVisionKit";
import { BusinessError } from "@kit.BasicServicesKit";
import { promptAction } from "@kit.ArkUI";
import { util } from "@kit.ArkTS";
import { fileIo } from "@kit.CoreFileKit";

/**
 * 人像提取服务
 * 提供图片URI到PixelMap转换、人脸检测、主体分割等功能
 */
export class PortraitExtractionService {
  /**
   * 检查设备是否支持主体分割
   */
  static isSupportSegment(): boolean {
    return canIUse('SystemCapability.AI.Vision.SubjectSegmentation');
  }

  /**
   * 将URI转换为PixelMap
   * @param uri 图片URI
   * @returns PixelMap对象
   */
  static async uriToPixelMap(uri: string): Promise<image.PixelMap | null> {
    try {
      console.info(`开始转换URI到PixelMap，URI: ${uri}`);
      
      // 尝试直接使用URI创建ImageSource
      const imageSource = image.createImageSource(uri);
      const pixelMap = await imageSource.createPixelMap();
      
      console.info(`URI转PixelMap成功`);
      return pixelMap;
    } catch (error) {
      const err = error as BusinessError;
      console.error(`URI转PixelMap失败：错误码=${err.code}，错误信息=${err.message}，URI=${uri}`);
      
      // 如果直接创建失败，尝试从文件读取
      try {
        console.info(`尝试从文件读取方式转换URI: ${uri}`);
        const file = fileIo.openSync(uri, fileIo.OpenMode.READ_ONLY);
        const stat = fileIo.statSync(file.fd);
        const arrayBuffer = new ArrayBuffer(stat.size);
        fileIo.readSync(file.fd, arrayBuffer);
        fileIo.closeSync(file);
        
        // 从ArrayBuffer创建ImageSource
        const imageSource = image.createImageSource(arrayBuffer);
        const pixelMap = await imageSource.createPixelMap();
        console.info(`从文件读取方式转换成功`);
        return pixelMap;
      } catch (fileError) {
        const fileErr = fileError as BusinessError;
        console.error(`从文件读取方式也失败：错误码=${fileErr.code}，错误信息=${fileErr.message}`);
        return null;
      }
    }
  }

  /**
   * 检测图片中是否有人脸
   * @param pixelMap 图片PixelMap
   * @returns 是否检测到人脸
   */
  static async detectFace(pixelMap: image.PixelMap): Promise<boolean> {
    try {
      faceDetector.init();
      const visionInfo: faceDetector.VisionInfo = {
        pixelMap: pixelMap,
      };
      const faces: faceDetector.Face[] = await faceDetector.detect(visionInfo);
      return faces.length > 0;
    } catch (error) {
      const err = error as BusinessError;
      console.error(`人脸检测失败：错误码=${err.code}，错误信息=${err.message}`);
      return false;
    }
  }

  /**
   * 执行主体分割，提取人像（去除黑色背景）
   * @param pixelMap 原始图片PixelMap
   * @returns 分割后的前景图PixelMap（背景透明），如果失败返回null
   */
  static async extractPortrait(pixelMap: image.PixelMap): Promise<image.PixelMap | null> {
    try {
      // 检查是否支持主体分割
      if (!PortraitExtractionService.isSupportSegment()) {
        console.error('当前设备不支持主体分割');
        return null;
      }

      // 执行主体分割
      const visionInfo: subjectSegmentation.VisionInfo = {
        pixelMap: pixelMap
      };

      const result = await subjectSegmentation.doSegmentation(visionInfo, {
        enableSubjectForegroundImage: true // 要求返回主体前景图
      });

      const foregroundImage = result.fullSubject.foregroundImage;
      if (!foregroundImage) {
        return null;
      }

      // 去除黑色背景
      return await PortraitExtractionService.removeBlackBackground(foregroundImage);
    } catch (error) {
      const err = error as BusinessError;
      console.error(`主体分割失败：错误码=${err.code}，错误信息=${err.message}`);
      return null;
    }
  }

  /**
   * 去除黑色背景，将黑色像素设为透明
   */
  private static async removeBlackBackground(foreground: image.PixelMap): Promise<image.PixelMap | null> {
    try {
      const imageInfo = await foreground.getImageInfo();
      const width = imageInfo.size.width;
      const height = imageInfo.size.height;

      // 创建缓冲区来读取像素数据
      const pixelBuffer = new ArrayBuffer(width * height * 4);
      const pixelArray = new Uint8Array(pixelBuffer);
      
      // 读取像素数据到缓冲区
      await foreground.readPixelsToBuffer(pixelArray);
      const pixelView = new Uint8Array(pixelArray);

      // 创建新的RGBA像素数组
      const outputBuffer = new ArrayBuffer(width * height * 4);
      const outputArray = new Uint8Array(outputBuffer);

      // 遍历每个像素，将黑色背景设为透明
      for (let i = 0; i < width * height; i++) {
        const idx = i * 4;
        const r = pixelView[idx];
        const g = pixelView[idx + 1];
        const b = pixelView[idx + 2];

        // 判断是否为黑色背景（RGB值都小于40）
        if (r < 40 && g < 40 && b < 40) {
          // 背景：设为透明
          outputArray[idx] = 0;
          outputArray[idx + 1] = 0;
          outputArray[idx + 2] = 0;
          outputArray[idx + 3] = 0; // Alpha = 0 (透明)
        } else {
          // 前景：保持原色，不透明
          outputArray[idx] = r;
          outputArray[idx + 1] = g;
          outputArray[idx + 2] = b;
          outputArray[idx + 3] = 255; // Alpha = 255 (不透明)
        }
      }

      // 从像素数组创建新的PixelMap
      const imageSource = image.createImageSource(outputBuffer);
      const pixelMap = await imageSource.createPixelMap({
        desiredSize: { width: width, height: height },
        desiredPixelFormat: image.PixelMapFormat.RGBA_8888
      });
      return pixelMap;
    } catch (error) {
      const err = error as BusinessError;
      console.error(`去除黑色背景失败：${err.message}`);
      return foreground; // 失败时返回原图
    }
  }

  /**
   * 将PixelMap转换为base64字符串（使用PNG格式以支持透明背景）
   * @param pixelMap PixelMap对象
   * @returns base64字符串（不包含data:image前缀）
   */
  static async pixelMapToBase64(pixelMap: image.PixelMap): Promise<string> {
    try {
      const imagePacker = image.createImagePacker();
      // 使用PNG格式以保留透明背景
      const arrayBuffer = await imagePacker.packing(pixelMap, {
        format: 'image/png',
        quality: 100
      });

      // 将ArrayBuffer转换为base64
      const uint8Array = new Uint8Array(arrayBuffer);
      const base64Helper = new util.Base64Helper();
      return base64Helper.encodeToStringSync(uint8Array);
    } catch (error) {
      const err = error as BusinessError;
      console.error(`PixelMap转base64失败：错误码=${err.code}，错误信息=${err.message}`);
      return '';
    }
  }

  /**
   * 完整的人像提取流程：URI -> PixelMap -> 人脸检测 -> 主体分割 -> base64
   * @param uri 图片URI
   * @returns base64字符串（包含data:image前缀），如果失败返回空字符串
   */
  static async extractPortraitFromUri(uri: string): Promise<string> {
    try {
      // 1. URI转PixelMap
      const pixelMap = await PortraitExtractionService.uriToPixelMap(uri);
      if (!pixelMap) {
        promptAction.showToast({ message: '图片加载失败，请重试' });
        return '';
      }

      // 2. 人脸检测
      const hasFace = await PortraitExtractionService.detectFace(pixelMap);
      if (!hasFace) {
        promptAction.showToast({ message: '图片中没有检测到人脸，请重新选择图片' });
        return '';
      }

      // 3. 主体分割
      const foregroundImage = await PortraitExtractionService.extractPortrait(pixelMap);
      if (!foregroundImage) {
        promptAction.showToast({ message: '人像提取失败，请重试' });
        return '';
      }

      // 4. 转换为base64
      const base64 = await PortraitExtractionService.pixelMapToBase64(foregroundImage);
      if (!base64) {
        promptAction.showToast({ message: '图片转换失败，请重试' });
        return '';
      }

      return `data:image/png;base64,${base64}`;
    } catch (error) {
      const err = error as BusinessError;
      console.error(`人像提取流程失败：错误码=${err.code}，错误信息=${err.message}`);
      promptAction.showToast({ message: '人像提取失败，请重试' });
      return '';
    }
  }

  /**
   * 完整的人像提取流程：返回PixelMap对象
   * @param uri 图片URI
   * @returns 分割后的前景图PixelMap，如果失败返回null
   */
  static async extractPortraitPixelMapFromUri(uri: string): Promise<image.PixelMap | null> {
    try {
      // 1. URI转PixelMap
      const pixelMap = await PortraitExtractionService.uriToPixelMap(uri);
      if (!pixelMap) {
        promptAction.showToast({ message: '图片加载失败，请重试' });
        return null;
      }

      // 2. 人脸检测
      const hasFace = await PortraitExtractionService.detectFace(pixelMap);
      if (!hasFace) {
        promptAction.showToast({ message: '图片中没有检测到人脸，请重新选择图片' });
        return null;
      }

      // 3. 主体分割
      const foregroundImage = await PortraitExtractionService.extractPortrait(pixelMap);
      if (!foregroundImage) {
        promptAction.showToast({ message: '人像提取失败，请重试' });
        return null;
      }

      return foregroundImage;
    } catch (error) {
      const err = error as BusinessError;
      console.error(`人像提取流程失败：错误码=${err.code}，错误信息=${err.message}`);
      promptAction.showToast({ message: '人像提取失败，请重试' });
      return null;
    }
  }
}

