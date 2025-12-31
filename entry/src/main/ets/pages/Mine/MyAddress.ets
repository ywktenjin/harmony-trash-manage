
import { AppStorageV2, promptAction } from '@kit.ArkUI'; // 用于提示框反馈
import { AddressEntity } from '../../api/types';
import { GetAddrListByUserid, deleteAddr } from '../../api/addressApi';
import { USER_INFO_STORAGE_KEY } from '../../common/StorageKeys';
import { PreferencesUtil } from '@pura/harmony-utils';
import { UserInfoType } from '../../bean/TypeBean';

@Builder
export function MyAddressBuilder(){
  MyAddress()// 修正1：标签调用组件
}

@Component
export struct MyAddress { // 修正2：移除多余括号
  // 修正3：路由栈初始化为null，不手动new
  pathStack: NavPathStack = AppStorageV2.connect(NavPathStack, 'navStack', () => new NavPathStack())!
  // 优化：设默认标题（或保留空值，跳转时传参）
  name: string = '收货地址';

  // 地址列表数据
  @State addressList: AddressEntity[] = [];
  @State isLoading: boolean = false; // 加载状态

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

  // 加载地址列表
  async loadAddressList() {
    const userId = this.getUserId();
    if (!userId) {
      promptAction.showToast({ message: '请先登录', duration: 2000 });
      return;
    }

    this.isLoading = true;
    try {
      const result = await GetAddrListByUserid(userId);
      console.log('[MyAddress] 获取地址列表结果:', JSON.stringify(result, null, 2));
      console.log('[MyAddress] result.code:', result.code);
      console.log('[MyAddress] result.data:', result.data);
      console.log('[MyAddress] result.data类型:', typeof result.data);
      console.log('[MyAddress] result.data是否为数组:', Array.isArray(result.data));
      
      if (result.code === 200) {
        // 检查 data 是否是数组
        if (Array.isArray(result.data)) {
          // 确保数据格式正确，统一处理 isDefault 和 isdefault 字段
          const normalizedList: AddressEntity[] = [];
          let hasDefaultAddress = false;
          for (let i = 0; i < result.data.length; i++) {
            const addr = result.data[i];
            const normalizedAddr: AddressEntity = {
              id: addr.id,
              userid: addr.userid,
              name: addr.name,
              phone: addr.phone,
              province: addr.province,
              city: addr.city,
              address: addr.address,
              addtime: addr.addtime,
              receiver: addr.receiver,
              tel: addr.tel,
              area: addr.area,
              detailaddr: addr.detailaddr
            };
            
            // 处理默认地址字段：优先使用 isdefault（后端字段），如果已经有默认地址了，后面的都设为非默认
            const rawIsDefault = addr.isdefault !== undefined ? addr.isdefault : addr.isDefault;
            let isDefault = false;
            if (rawIsDefault !== undefined && rawIsDefault !== null) {
              if (typeof rawIsDefault === 'boolean') {
                isDefault = rawIsDefault;
              } else if (typeof rawIsDefault === 'string') {
                isDefault = rawIsDefault === '1' || rawIsDefault === 'true';
              } else if (typeof rawIsDefault === 'number') {
                isDefault = rawIsDefault === 1;
              }
            }
            
            // 如果已经有默认地址了，后续的地址都设为非默认（确保只有一个默认地址）
            if (hasDefaultAddress && isDefault) {
              isDefault = false;
            } else if (isDefault) {
              hasDefaultAddress = true;
            }
            
            normalizedAddr.isDefault = isDefault ? 1 : 0;
            normalizedAddr.isdefault = isDefault ? 1 : 0;
            normalizedList.push(normalizedAddr);
          }
          
          this.addressList = normalizedList;
          console.log('[MyAddress] 地址列表加载成功，共', this.addressList.length, '条');
          // 即使列表为空，也不显示错误提示，只是显示空列表
        } else {
          console.error('[MyAddress] result.data 不是数组:', result.data);
          this.addressList = [];
          promptAction.showToast({ message: '地址列表格式错误', duration: 2000 });
        }
      } else {
        console.log('[MyAddress] 地址列表加载失败，code:', result.code, 'message:', result.message);
        this.addressList = [];
        // 只有在明确失败时才显示错误提示
        if (result.code !== 200) {
          promptAction.showToast({ message: result.message || '获取地址列表失败', duration: 2000 });
        }
      }
    } catch (error) {
      console.error('加载地址列表失败:', error);
      promptAction.showToast({ message: '加载地址列表失败', duration: 2000 });
      this.addressList = [];
    } finally {
      this.isLoading = false;
    }
  }

  // 删除地址
  async handleDeleteAddress(item: AddressEntity) {
    if (!item.id) {
      promptAction.showToast({ message: '地址ID无效', duration: 2000 });
      return;
    }

    try {
      const result = await deleteAddr({ "id": item.id });
      if (result.code === 200) {
        promptAction.showToast({ message: '删除成功', duration: 2000 });
        // 重新加载地址列表
        await this.loadAddressList();
      } else {
        promptAction.showToast({ message: result.message || '删除失败', duration: 2000 });
      }
    } catch (error) {
      console.error('删除地址失败:', error);
      promptAction.showToast({ message: '删除失败', duration: 2000 });
    }
  }

  // 设置默认地址（仅更新本地状态，不调用接口）
  handleSetDefaultAddress(item: AddressEntity) {
    if (!item.id) {
      return;
    }

    console.log('[MyAddress] 设置默认地址，目标ID:', item.id);

    // 更新本地数据状态，立即触发UI更新
    // 创建新数组，确保触发 @State 的更新
    const updatedList: AddressEntity[] = [];
    for (let i = 0; i < this.addressList.length; i++) {
      const addr = this.addressList[i];
      const isSelected = addr.id === item.id;
      const updatedAddr: AddressEntity = {
        id: addr.id,
        userid: addr.userid,
        name: addr.name,
        phone: addr.phone,
        province: addr.province,
        city: addr.city,
        address: addr.address,
        isDefault: isSelected ? 1 : 0,
        isdefault: isSelected ? 1 : 0,
        addtime: addr.addtime,
        receiver: addr.receiver,
        tel: addr.tel,
        area: addr.area,
        detailaddr: addr.detailaddr
      };
      updatedList.push(updatedAddr);
    }
    
    // 直接赋值新数组，触发 @State 更新和 UI 重新渲染
    this.addressList = updatedList;
  }

  // 跳转到编辑地址页面
  navigateToEdit(item: AddressEntity) {
    // 使用AppStorage传递编辑的地址数据
    AppStorage.setOrCreate('EDIT_ADDRESS_DATA', JSON.stringify(item));
    this.getValidPathStack()?.pushPathByName('adddizhi', null, false);
  }

  private getValidPathStack(): NavPathStack | null {
    try {
      const info = this.queryNavigationInfo();
      return info?.pathStack || null;
    } catch (e) {
      console.error("queryNavigationInfo failed:", e);
      return null;
    }
  }
  // 获取完整地址字符串
  getFullAddress(item: AddressEntity): string {
    // 优先使用标准字段，如果没有则使用后端字段
    const province = item.province || '';
    const city = item.city || '';
    const address = item.address || item.detailaddr || '';
    const area = item.area || '';
    
    // 如果有标准字段，组合标准字段
    if (province || city || address) {
      return `${province}${city}${address}`;
    }
    // 否则使用 area 和 detailaddr
    if (area || address) {
      return `${area}${address}`;
    }
    return '';
  }

  // 获取收货人姓名
  getRecipientName(item: AddressEntity): string {
    return item.name || item.receiver || '';
  }

  // 获取联系电话
  getContactPhone(item: AddressEntity): string {
    return item.phone || item.tel || '';
  }

  // 判断是否为默认地址（只有一个地址可以是默认的）
  isDefaultAddress(item: AddressEntity): boolean {
    // 优先使用标准字段 isDefault
    if (item.isDefault !== undefined && item.isDefault !== null) {
      if (typeof item.isDefault === 'boolean') {
        return item.isDefault;
      }
      if (typeof item.isDefault === 'string') {
        return item.isDefault === '1' || item.isDefault === 'true';
      }
      if (typeof item.isDefault === 'number') {
        return item.isDefault === 1;
      }
    }
    
    // 如果 isDefault 不存在，使用后端字段 isdefault
    if (item.isdefault !== undefined && item.isdefault !== null) {
      if (typeof item.isdefault === 'boolean') {
        return item.isdefault;
      }
      if (typeof item.isdefault === 'string') {
        return item.isdefault === '1' || item.isdefault === 'true';
      }
      if (typeof item.isdefault === 'number') {
        return item.isdefault === 1;
      }
    }
    
    // 如果两个字段都不存在或都是 0/null/undefined，返回 false（不是默认地址）
    return false;
  }

  // 构建地址卡片项
  @Builder
  buildAddressItem(item: AddressEntity) {
    Column() {
      // 地址信息区域
      Column() {
        // 收货人
        Row() {
          Image($r('app.media.shouhuoren'))
            .width(16)
            .height(16)
            .margin({ right: 8 })
            .opacity(0.6)
          
          Text('收货人:')
            .fontSize(14)
            .fontColor('#666666')
            .margin({ right: 8 })
          
          Text(this.getRecipientName(item))
            .fontSize(14)
            .fontColor('#333333')
        }
        .width('100%')
        .margin({ bottom: 12 })
        .justifyContent(FlexAlign.Start)

        // 联系电话
        Row() {
          Image($r('app.media.b_phone'))
            .width(16)
            .height(16)
            .margin({ right: 8 })
            .opacity(0.6)
          
          Text('联系电话:')
            .fontSize(14)
            .fontColor('#666666')
            .margin({ right: 8 })
          
          Text(this.getContactPhone(item))
            .fontSize(14)
            .fontColor('#333333')
        }
        .width('100%')
        .margin({ bottom: 12 })
        .justifyContent(FlexAlign.Start)

        // 收货地址
        Row() {
          Image($r('app.media.b_address'))
            .width(16)
            .height(16)
            .margin({ right: 8 })
            .opacity(0.6)
          
          Text('收货地址:')
            .fontSize(14)
            .fontColor('#666666')
            .margin({ right: 8 })
          
          Text(this.getFullAddress(item))
            .fontSize(14)
            .fontColor('#333333')
            .maxLines(2)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .layoutWeight(1)
        }
        .width('100%')
        .justifyContent(FlexAlign.Start)
        .alignItems(VerticalAlign.Top)
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)
      .padding({ top: 16, bottom: 16, left: 16, right: 16 })

      // 操作按钮区域
      Row() {
        // 设为默认地址
        Row() {
          Image(this.isDefaultAddress(item) ? $r('app.media.icon_choose1') : $r('app.media.icon_choose0'))
            .width(18)
            .height(18)
            .margin({ right: 6 })
          
          Text('设为默认地址')
            .fontSize(14)
            .fontColor('#666666')
        }
        .onClick(() => {
          this.handleSetDefaultAddress(item);
        })

        Blank()

        // 编辑
        Row() {
          Image($r('app.media.edit'))
            .width(16)
            .height(16)
            .margin({ right: 6 })
            .opacity(0.6)
          
          Text('编辑')
            .fontSize(14)
            .fontColor('#666666')
        }
        .margin({ right: 24 })
        .onClick(() => {
          this.navigateToEdit(item);
        })

        // 删除
        Row() {
          Image($r('app.media.delete'))
            .width(16)
            .height(16)
            .margin({ right: 6 })
            .opacity(0.6)
          
          Text('删除')
            .fontSize(14)
            .fontColor('#666666')
        }
        .onClick(() => {
          // 显示确认删除提示
          promptAction.showDialog({
            title: '确认删除',
            message: '确定要删除这个地址吗？',
            buttons: [
              {
                text: '取消',
                color: '#666666'
              },
              {
                text: '删除',
                color: '#FF3B30'
              }
            ]
          }).then((result) => {
            if (result.index === 1) {
              // 用户点击了删除按钮
              this.handleDeleteAddress(item);
            }
          }).catch((err: Error) => {
            console.error('删除确认对话框错误:', err);
          });
        })
      }
      .width('100%')
      .height(44)
      .padding({ left: 16, right: 16 })
      .border({
        width: { top: 1 },
        color: '#F0F0F0'
      })
      .justifyContent(FlexAlign.SpaceBetween)
    }
    .width('100%')
    .backgroundColor('#F8F8F8')
    .borderRadius(12)
    .margin({ left: 16, right: 16, top: 12, bottom: 0 })
    .padding({ bottom: 0 })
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
          Text('我的收货地址')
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

        // 内容区域 - 地址列表
        Scroll() {
          Column() {
            if (this.addressList.length > 0) {
              ForEach(this.addressList, (item: AddressEntity, index: number) => {
                this.buildAddressItem(item)
              }, (item: AddressEntity, index: number) => {
                return `${item.id || index}_${item.isDefault || 0}_${item.isdefault || 0}`
              })
            } else {
              // 空状态
              Column() {
                Text('暂无收货地址')
                  .fontSize(16)
                  .fontColor('#999999')
                  .margin({ top: 100 })
              }
              .width('100%')
              .justifyContent(FlexAlign.Center)
            }
            Row(){}.layoutWeight(1)
          }
          .width('100%')
          .padding({ top: 8, bottom: 16 })
        }
        .layoutWeight(1)
        .width('100%')
        .backgroundColor('#FFFFFF')
        .scrollBar(BarState.Auto)

        // 底部按钮
        Button('添加新地址')
          .width('100%')
          .height(70)
          .backgroundColor('#1E87FF')
          .fontColor('#FFFFFF')
          .fontSize(16)
          .fontWeight(500)
          .borderRadius(0)
          .margin({ left: 0, right: 0, bottom: 0, top: 0 })
          .onClick(() => {
            // 清除编辑数据，确保是新增模式
            AppStorage.setOrCreate('EDIT_ADDRESS_DATA', '');
            this.getValidPathStack()?.pushPathByName('adddizhi', null, false);
          })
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
    .onVisibleAreaChange([0.0, 1.0], (isExpanding: boolean, currentRatio: number) => {

      console.info('TabContent1 isExpanding:' + isExpanding + ', currentRatio:' + currentRatio)

      if (isExpanding && currentRatio >= 0) {

        this.loadAddressList();
      }

      if (!isExpanding && currentRatio <= 1.0) {

        console.info(`页面record---开始消失`)

      }

    })
    .onAppear(() => {
      // 页面显示时刷新地址列表（包括从其他页面返回时）
      this.loadAddressList();
    })
  }

  aboutToAppear() {
    // 页面首次加载时获取地址列表
    this.loadAddressList();
  }

  aboutToDisappear() {
    // 页面离开时清除编辑数据
    AppStorage.setOrCreate('EDIT_ADDRESS_DATA', '');
  }
}