import fs from '@ohos.file.fs';
import { BusinessError } from '@kit.BasicServicesKit';
import common from '@ohos.app.ability.common';
import util from '@ohos.util';

/**
 * 文件生成工具类
 * 用于将HTML内容转换为docx文件并保存到沙箱
 */
export class FileShareUtils {

  /**
   * 生成简单的docx文件内容（包含HTML格式）
   * @param htmlContent HTML内容
   * @param fileName 文件名
   * @returns docx文件的字节数组
   */
  static generateDocxContent(htmlContent: string, fileName: string): ArrayBuffer {
    try {
      // 创建一个简单的HTML文档结构，包含样式信息
      const fullHtmlContent = `
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>${fileName}</title>
    <style>
        body {
            font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Oxygen, Ubuntu, Cantarell, sans-serif;
            font-size: 16px;
            line-height: 1.6;
            margin: 20px;
            color: #333;
        }
        p {
            margin: 0 0 12px 0;
        }
        h1, h2, h3, h4, h5, h6 {
            margin: 16px 0 8px 0;
            font-weight: bold;
        }
        h1 { font-size: 24px; }
        h2 { font-size: 20px; }
        h3 { font-size: 18px; }
        strong, b { font-weight: bold; }
        em, i { font-style: italic; }
        u { text-decoration: underline; }
        s, strike { text-decoration: line-through; }
        ul, ol {
            margin: 8px 0;
            padding-left: 24px;
        }
        li {
            margin: 4px 0;
        }
        blockquote {
            margin: 12px 0;
            padding: 8px 16px;
            border-left: 4px solid #ccc;
            background-color: #f9f9f9;
            font-style: italic;
        }
        hr {
            border: none;
            border-top: 1px solid #ccc;
            margin: 16px 0;
        }
        .tox-tpl--checkmark, .tox-tpl--cross {
            display: inline-block;
            margin-right: 4px;
        }
    </style>
</head>
<body>
    ${htmlContent || '<p>空文档</p>'}
</body>
</html>`;

      // 将HTML内容转换为字节数组
      const encoder = new util.TextEncoder();
      return encoder.encodeInto(fullHtmlContent).buffer;

    } catch (error) {
      console.error('生成docx内容失败:', error);
      // 如果HTML处理失败，回退到纯文本
      const encoder = new util.TextEncoder();
      const textContent = FileShareUtils.htmlToText(htmlContent);
      return encoder.encodeInto(textContent).buffer;
    }
  }

  /**
   * HTML转纯文本的备用方法
   */
  private static htmlToText(htmlContent: string): string {
    let text = htmlContent
      .replace(/<br\s*\/?>/gi, '\n')
      .replace(/<\/p>/gi, '\n\n')
      .replace(/<\/div>/gi, '\n')
      .replace(/<[^>]*>/g, '')
      .replace(/&nbsp;/g, ' ')
      .replace(/&lt;/g, '<')
      .replace(/&gt;/g, '>')
      .replace(/&amp;/g, '&')
      .replace(/&quot;/g, '"')
      .replace(/\n\s*\n/g, '\n\n')
      .trim();
    return text;
  }

  /**
   * 保存文件到应用沙箱目录
   * @param content 文件内容
   * @param fileName 文件名
   * @returns 文件路径
   */
  private static async saveFileToCache(content: ArrayBuffer, fileName: string): Promise<string> {
    try {
      const context = getContext() as common.UIAbilityContext;
      const filesDir = context.filesDir;
      const fileDir = `${filesDir}/文件排版`;

      // 确保目录存在
      if (!fs.accessSync(fileDir)) {
        fs.mkdirSync(fileDir);
      }

      const filePath = `${fileDir}/${fileName}`;

      // 写入文件
      const file = fs.openSync(filePath, fs.OpenMode.WRITE_ONLY | fs.OpenMode.CREATE);
      fs.writeSync(file.fd, content);
      fs.closeSync(file.fd);

      return filePath;
    } catch (error) {
      console.error('保存文件失败:', error);
      throw new Error(`保存文件失败: ${error.message}`);
    }
  }

  /**
   * 更新沙箱中现有文件的内容
   * @param content 文件内容
   * @param filePath 文件路径
   * @returns 是否更新成功
   */
  static async updateFileInCache(content: ArrayBuffer, filePath: string): Promise<boolean> {
    try {
      // 检查文件是否存在
      if (!fs.accessSync(filePath)) {
        console.error('文件不存在，无法更新:', filePath);
        return false;
      }

      // 写入文件（覆盖现有内容）
      const file = fs.openSync(filePath, fs.OpenMode.WRITE_ONLY | fs.OpenMode.CREATE);
      fs.writeSync(file.fd, content);
      fs.closeSync(file.fd);

      console.log('文件更新成功:', filePath);
      return true;
    } catch (error) {
      console.error('更新文件失败:', error);
      return false;
    }
  }

  /**
   * 生成docx文件并保存到沙箱
   * @param htmlContent HTML内容（包含样式）
   * @param fileName 文件名（可选，默认使用时间戳）
   * @returns 保存的文件路径
   */
  static async generateDocxFile(htmlContent: string, fileName?: string): Promise<string> {
    try {
      // 生成文件名
      const timestamp = new Date().toISOString().replace(/[:.]/g, '-');
      const finalFileName = fileName || `文件排版_${timestamp}.docx`;

      // 生成docx内容（现在包含HTML格式）
      const docxContent = FileShareUtils.generateDocxContent(htmlContent, finalFileName);

      // 保存文件到沙箱
      const filePath = await FileShareUtils.saveFileToCache(docxContent, finalFileName);

      console.log('docx文件生成成功:', filePath);
      return filePath;

    } catch (error) {
      console.error('生成docx文件失败:', error);
      throw new Error(`生成文件失败: ${error.message}`);
    }
  }
}