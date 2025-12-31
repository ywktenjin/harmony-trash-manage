// utils/ImagePickerManager.ts
import {
  PickerController,
  PickerOptions,
  ClickType,
  ItemInfo,
  ReminderMode,
} from '@ohos.file.PhotoPickerComponent';
import photoAccessHelper from '@ohos.file.photoAccessHelper';

export type OnImageSelectedCallback = (uris: string[]) => void;

export class ImagePickerManager {
  pickerOptions: PickerOptions;
  pickerController: PickerController;
  private selectedUris: string[] = [];
  private onSelectedCallback: OnImageSelectedCallback | null = null;

  constructor(maxSelectNumber: number = 1) {
    this.pickerController = new PickerController();
    this.pickerOptions = new PickerOptions();

    this.pickerOptions.MIMEType = photoAccessHelper.PhotoViewMIMETypes.IMAGE_VIDEO_TYPE;
    this.pickerOptions.maxSelectNumber = maxSelectNumber; // 👈 动态设置
    this.pickerOptions.maxSelectedReminderMode = ReminderMode.TOAST;
    this.pickerOptions.isSearchSupported = false;
    this.pickerOptions.isPhotoTakingSupported = false;
  }

  // 可选：提供方法在运行时更新最大数量（谨慎使用，因 PhotoPickerComponent 可能不响应动态变更）
  setMaxSelectNumber(max: number): void {
    this.pickerOptions.maxSelectNumber = max;
  }

  // 设置预选图片
  setPreselectedUris(uris: string[]): void {
    this.selectedUris = [...uris];
    this.pickerOptions.preselectedUris = [...this.selectedUris];
  }

  // 获取当前选中的 URI 列表
  getSelectedUris(): string[] {
    return [...this.selectedUris];
  }

  // 注册选择回调
  onImageSelected(callback: OnImageSelectedCallback): void {
    this.onSelectedCallback = callback;
  }

  // 内部处理点击事件（供 PhotoPickerComponent 使用）
  handleItemClicked = (itemInfo: ItemInfo, clickType: ClickType): boolean => {
    if (!itemInfo?.uri) return false;

    const uri = itemInfo.uri;

    if (clickType === ClickType.SELECTED) {
      if (!this.selectedUris.includes(uri)) {
        this.selectedUris.push(uri);
      }
    } else if (clickType === ClickType.DESELECTED) {
      this.selectedUris = this.selectedUris.filter(item => item !== uri);
    }

    // 同步到 pickerOptions（用于 UI 预选状态）
    this.pickerOptions.preselectedUris = [...this.selectedUris];

    // 触发外部回调
    this.onSelectedCallback?.(this.getSelectedUris());

    return true;
  };

  // 清空已选图片
  clearSelection(): void {
    this.selectedUris = [];
    this.pickerOptions.preselectedUris = [];
    this.onSelectedCallback?.(this.getSelectedUris());
  }
}