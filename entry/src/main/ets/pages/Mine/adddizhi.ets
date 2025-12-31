
import { AppStorageV2, promptAction } from '@kit.ArkUI'; // 用于提示框反馈
import { showDialogAddress } from '@abner/dialog';
import { addAddr, EditAddr } from '../../api/addressApi';
import { AddressEntity, AddAddrParams, EditAddrParams, BaseResult, StateEntity } from '../../api/types';
import { USER_INFO_STORAGE_KEY } from '../../common/StorageKeys';
import { PreferencesUtil } from '@pura/harmony-utils';
import { UserInfoType } from '../../bean/TypeBean';

interface AddressTitleBarAttribute {
  titleText?: string
}

interface AddressDialogOptions {
  titleBarAttribute?: AddressTitleBarAttribute
  defaultValue?: string[]
  confirmClick?: (value: string[], index: number[]) => void
}

@Builder
export function adddizhiBuilder(){
  adddizhi()// 修正1：标签调用组件
}

@Component
export struct adddizhi { // 修正2：移除多余括号
  // 修正3：路由栈初始化为null，不手动new
  pathStack: NavPathStack = AppStorageV2.connect(NavPathStack, 'navStack', () => new NavPathStack())!
  // 优化：设默认标题（或保留空值，跳转时传参）
  name: string = '添加新地址';

  // 表单数据
  @State recipientName: string = ''; // 收货人
  @State contactPhone: string = ''; // 联系电话
  @State selectedProvince: string = ''; // 省份
  @State selectedCity: string = ''; // 城市
  @State detailedAddress: string = ''; // 详细地址
  @State isEditMode: boolean = false; // 是否为编辑模式
  @State editAddressId: string | number = ''; // 编辑的地址ID
  @State pageTitle: string = '添加新地址'; // 页面标题

  // 获取用户ID
  private getUserId(): string {
    try {
      const stored = PreferencesUtil.getStringSync(USER_INFO_STORAGE_KEY, '');
      if (stored) {
        const userInfo: UserInfoType = JSON.parse(stored);
        return userInfo.user_id || '';
      }
    } catch (e) {
      console.error('获取用户信息失败:', e);
    }
    return '';
  }

  // 获取地区显示文本
  getRegionText(): string {
    if (this.selectedProvince && this.selectedCity) {
      return `${this.selectedProvince} ${this.selectedCity}`;
    }
    return '请选择区域';
  }

  // 初始化编辑数据
  initEditData() {
    try {
      const editDataStr = AppStorage.get<string>('EDIT_ADDRESS_DATA');
      if (editDataStr && editDataStr.trim()) {
        const editData: AddressEntity = JSON.parse(editDataStr);
        this.isEditMode = true;
        this.editAddressId = editData.id || '';
        // 优先使用标准字段，如果没有则使用后端字段
        this.recipientName = editData.name || editData.receiver || '';
        this.contactPhone = editData.phone || editData.tel || '';
        
        // 处理地区和详细地址
        if (editData.province && editData.city) {
          // 如果已有标准字段，直接使用
          this.selectedProvince = editData.province;
          this.selectedCity = editData.city;
        } else if (editData.area) {
          // 如果只有 area 字段，尝试解析（格式可能是"湖南省长沙市"）
          const areaStr = editData.area;
          // 简单处理：如果是"省+市"格式，尝试拆分
          // 这里可能需要根据实际情况调整
          if (areaStr.includes('省') && areaStr.includes('市')) {
            const parts = areaStr.split('市');
            this.selectedProvince = parts[0] + '省';
            this.selectedCity = parts[1] ? parts[1] + '市' : areaStr.replace(this.selectedProvince, '');
          } else {
            // 无法解析，先尝试匹配
            this.selectedProvince = '';
            this.selectedCity = areaStr;
          }
        }
        
        this.detailedAddress = editData.address || editData.detailaddr || '';
        this.pageTitle = '编辑地址';
      } else {
        this.isEditMode = false;
        this.pageTitle = '添加新地址';
      }
    } catch (e) {
      console.error('初始化编辑数据失败:', e);
      this.isEditMode = false;
      this.pageTitle = '添加新地址';
    }
  }

  // 提交表单（新增或编辑）
  async handleSubmit() {
    // 表单验证
    if (!this.recipientName.trim()) {
      promptAction.showToast({ message: '请输入收货人姓名', duration: 2000 });
      return;
    }
    if (!this.contactPhone.trim()) {
      promptAction.showToast({ message: '请输入联系电话', duration: 2000 });
      return;
    }
    if (!this.selectedProvince || !this.selectedCity) {
      promptAction.showToast({ message: '请选择地区', duration: 2000 });
      return;
    }
    if (!this.detailedAddress.trim()) {
      promptAction.showToast({ message: '请输入详细地址', duration: 2000 });
      return;
    }

    const userId = this.getUserId();
    if (!userId) {
      promptAction.showToast({ message: '请先登录', duration: 2000 });
      return;
    }

    try {
      let result: BaseResult<StateEntity>;
      if (this.isEditMode && this.editAddressId) {
        // 编辑模式
        const editParams: EditAddrParams = {
          id: this.editAddressId,
          userid: userId,
          name: this.recipientName.trim(),
          phone: this.contactPhone.trim(),
          province: this.selectedProvince,
          city: this.selectedCity,
          address: this.detailedAddress.trim()
        };
        result = await EditAddr(editParams);
      } else {
        // 新增模式
        const addParams: AddAddrParams = {
          userid: userId,
          name: this.recipientName.trim(),
          phone: this.contactPhone.trim(),
          province: this.selectedProvince,
          city: this.selectedCity,
          address: this.detailedAddress.trim()
        };
        result = await addAddr(addParams);
      }

      if (result.code === 200) {
        promptAction.showToast({ 
          message: this.isEditMode ? '地址修改成功' : '地址添加成功', 
          duration: 2000 
        });
        // 延迟返回上一页
        setTimeout(() => {
          this.pathStack.pop();
        }, 500);
      } else {
        promptAction.showToast({ 
          message: result.message || (this.isEditMode ? '地址修改失败' : '地址添加失败'), 
          duration: 2000 
        });
      }
    } catch (error) {
      console.error('提交地址失败:', error);
      promptAction.showToast({ 
        message: this.isEditMode ? '地址修改失败' : '地址添加失败', 
        duration: 2000 
      });
    }
  }

  build() {
    NavDestination() {
      Column() {
        // 顶部导航栏
        Row() {
          Image($r('app.media.back'))
            .margin({left:15})
            .width(25)
            .height(25)
            .onClick(() => {
              this.pathStack.pop()
            })
          Text(this.pageTitle)
            .fontColor('#2B2B2B')
            .margin({left:30})
            .fontSize(20)
            .fontWeight(700)
            .layoutWeight(1)
            .letterSpacing(1.2)
        }
        .backgroundColor('#FFFFFF')
        .height(50)
        .width('100%')
        .justifyContent(FlexAlign.Start)
        .border({
          width: { bottom: 1 }, color: '#E6E6E6'
        })

        // 内容区域 - 表单
        Column() {
          // 收货人
          Row() {
            Text('收货人:')
              .fontSize(16)
              .fontColor('#2B2B2B')
              .width(90)
            
            TextInput({ placeholder: '请输入收货人姓名', text: this.recipientName })
              .layoutWeight(1)
              .fontSize(16)
              .fontColor('#333333')
              .placeholderColor('#999999')
              .backgroundColor(Color.Transparent)
              .onChange((value: string) => {
                this.recipientName = value;
              })
          }
          .width('100%')
          .height(56)
          .padding({ left: 24, right: 24 })
          .justifyContent(FlexAlign.Start)
          .alignItems(VerticalAlign.Center)
          .backgroundColor('#FFFFFF')
          .border({
            width: { bottom: 1 }, color: '#F0F0F0'
          })

          // 联系电话
          Row() {
            Text('联系电话:')
              .fontSize(16)
              .fontColor('#2B2B2B')
              .width(90)
            
            TextInput({ placeholder: '请输入电话号码', text: this.contactPhone })
              .layoutWeight(1)
              .fontSize(16)
              .fontColor('#333333')
              .placeholderColor('#999999')
              .backgroundColor(Color.Transparent)
              .type(InputType.PhoneNumber)
              .onChange((value: string) => {
                this.contactPhone = value;
              })
          }
          .width('100%')
          .height(56)
          .padding({ left: 24, right: 24 })
          .justifyContent(FlexAlign.Start)
          .alignItems(VerticalAlign.Center)
          .backgroundColor('#FFFFFF')
          .border({
            width: { bottom: 1 }, color: '#F0F0F0'
          })

          // 选择地区
          Row() {
            Text('选择地区:')
              .fontSize(16)
              .fontColor('#2B2B2B')
              .width(90)
            
            Row() {
              Text(this.getRegionText())
                .fontSize(16)
                .fontColor(this.selectedProvince ? '#333333' : '#999999')
                .layoutWeight(1)
              
              Image($r('app.media.right'))
                .width(16)
                .height(16)
                .margin({ left: 8 })
            }
            .layoutWeight(1)
            .justifyContent(FlexAlign.End)
            .alignItems(VerticalAlign.Center)
          }
          .width('100%')
          .height(56)
          .padding({ left: 24, right: 24 })
          .justifyContent(FlexAlign.Start)
          .alignItems(VerticalAlign.Center)
          .backgroundColor('#FFFFFF')
          .border({
            width: { bottom: 1 }, color: '#F0F0F0'
          })
          .onClick(() => {
            const options: AddressDialogOptions = {
              titleBarAttribute: { titleText: '选择地区' },
              defaultValue: this.selectedProvince && this.selectedCity 
                ? [this.selectedProvince, this.selectedCity] 
                : [],
              confirmClick: (value: string[], index: number[]) => {
                if (value && value.length >= 2) {
                  this.selectedProvince = value[0];
                  this.selectedCity = value[1];
                }
              }
            }
            showDialogAddress(options)
          })

          // 详细地址
          Row() {
            Text('详细地址:')
              .fontSize(16)
              .fontColor('#2B2B2B')
              .width(90)
            
            TextInput({ placeholder: '请输入收货地址', text: this.detailedAddress })
              .layoutWeight(1)
              .fontSize(16)
              .fontColor('#333333')
              .placeholderColor('#999999')
              .backgroundColor(Color.Transparent)
              .onChange((value: string) => {
                this.detailedAddress = value;
              })
          }
          .width('100%')
          .height(56)
          .padding({ left: 24, right: 24 })
          .justifyContent(FlexAlign.Start)
          .alignItems(VerticalAlign.Center)
          .backgroundColor('#FFFFFF')
        }
        .width('100%')
        .layoutWeight(1)
        .backgroundColor('#FFFFFF')
        .margin({ top: 8 })

        // 底部按钮
        Column() {
          Button(this.isEditMode ? '确认修改' : '确认添加')
            .width('90%')
            .height(48)
            .fontSize(18)
            .fontColor('#FFFFFF')
            .fontWeight(500)
            .backgroundColor('#1E87FF')
            .borderRadius(24)
            .margin({ top: 24, bottom: 24 })
            .onClick(() => {
              this.handleSubmit();
            })
        }
        .width('100%')
        .alignItems(HorizontalAlign.Center)
        .backgroundColor('#FFFFFF')

      }
      .width('100%')
      .height('100%')
      .backgroundColor('#FFFFFF')
    }
    .padding({top:30})
    .backgroundColor('#FFFFFF')
    .border({ width: { bottom: 1 }, color: '#E4E4E4' })
    .hideBackButton(true)
    .onReady((ctx: NavDestinationContext) => {
      this.pathStack = ctx.pathStack;
    })
  }

  aboutToAppear() {
    // 初始化编辑数据
    this.initEditData();
  }

  aboutToDisappear() {
    // 页面离开时清除编辑数据
    AppStorage.setOrCreate('EDIT_ADDRESS_DATA', '');
  }
}