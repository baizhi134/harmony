import { router, promptAction } from '@kit.ArkUI';
import { DataStore } from '../utils/DataStore';

@Entry
@Component
struct Profile {
  @State name: string = '';
  @State gender: string = '保密';
  @State phone: string = '';
  @State address: string = '';
  @State loading: boolean = true;
  @State currentPassword: string = '';
  @State newPassword: string = '';
  @State confirmPassword: string = '';
  private storedPassword: string = '';
  private originalPhone: string = '';

  async aboutToAppear(): Promise<void> {
    const dataStore = DataStore.getInstance();
    const login = await dataStore.getLoginStatus();
    const phone = login.phone ?? '';
    const userInfo = await dataStore.getUserByPhone(phone);
    if (userInfo) {
      this.name = userInfo.name;
      this.gender = '保密';
      this.phone = userInfo.phone;
      this.address = userInfo.address;
      this.storedPassword = userInfo.password ?? '';
      this.originalPhone = userInfo.phone;
    } else if (phone) {
      this.phone = phone;
      this.originalPhone = phone;
    }
    this.loading = false;
  }

  async saveProfile() {
    const dataStore = DataStore.getInstance();
    const login = await dataStore.getLoginStatus();
    const loginPhone = login.phone ?? '';
    const targetPhone = this.phone.trim() || loginPhone;

    if (!targetPhone) {
      promptAction.openToast({ message: '请填写电话', duration: 1800 });
      return;
    }

    // 如果更换了手机号，迁移用户信息
    if (this.originalPhone && this.originalPhone !== targetPhone) {
      await dataStore.migrateUserPhone(this.originalPhone, targetPhone, {
        name: this.name,
        phone: targetPhone,
        address: this.address,
        password: this.storedPassword
      });
    } else {
      await dataStore.saveUserInfo(this.name, targetPhone, this.address, this.storedPassword);
    }

    this.phone = targetPhone;
    this.originalPhone = targetPhone;
    await dataStore.saveLoginStatus(true, targetPhone);
    promptAction.openToast({ message: '已保存', duration: 1800 });
  }

  async changePassword() {
    const dataStore = DataStore.getInstance();
    const login = await dataStore.getLoginStatus();
    const targetPhone = (this.phone && this.phone.trim()) ? this.phone.trim() : (login.phone ?? '');

    if (!this.newPassword || !this.confirmPassword) {
      promptAction.openToast({ message: '请填写新密码并确认', duration: 1800 });
      return;
    }
    if (this.newPassword !== this.confirmPassword) {
      promptAction.openToast({ message: '两次输入的密码不一致', duration: 1800 });
      return;
    }
    // 校验旧密码（若之前未设置密码则不校验）
    if (this.storedPassword && this.currentPassword !== this.storedPassword) {
      promptAction.openToast({ message: '当前密码不正确', duration: 1800 });
      return;
    }

    await dataStore.saveUserInfo(this.name, targetPhone, this.address, this.newPassword);
    await dataStore.saveLoginStatus(true, targetPhone);
    this.storedPassword = this.newPassword;
    this.currentPassword = '';
    this.newPassword = '';
    this.confirmPassword = '';
    this.phone = targetPhone;
    promptAction.openToast({ message: '密码已更新', duration: 1800 });
  }

  async logout() {
    const dataStore = DataStore.getInstance();
    await dataStore.saveLoginStatus(false, '');
    promptAction.openToast({ message: '已登出', duration: 1500 });
    router.replaceUrl({ url: 'pages/Index' });
  }

  build() {
    Column() {
      // 顶部
      Row() {
        Text('←')
          .fontSize(24)
          .fontColor(Color.White)
          .onClick(() => router.back())
        Text('我的')
          .fontSize(18)
          .fontColor(Color.White)
          .margin({ left: 16 })
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })
      .backgroundColor('#2196F3')
      .alignItems(VerticalAlign.Center)

      if (this.loading) {
        Column() {
          Text('加载中...')
            .fontSize(16)
            .fontColor('#666666')
        }
        .layoutWeight(1)
        .width('100%')
        .justifyContent(FlexAlign.Center)
      } else {
        Scroll() {
          Column() {
            // 基本信息
            Column() {
              Text('个人信息')
                .fontSize(16)
                .fontWeight(FontWeight.Bold)
                .margin({ bottom: 12 })

              TextInput({ placeholder: '姓名', text: this.name })
                .width('100%')
                .height(44)
                .margin({ bottom: 12 })
                .onChange((v: string) => this.name = v)

              // 性别简单为单选按钮
              Row() {
                this.GenderChip('男');
                this.GenderChip('女');
                this.GenderChip('保密');
              }
              .margin({ bottom: 12 })

            TextInput({ placeholder: '电话', text: this.phone })
              .width('100%')
              .height(44)
              .margin({ bottom: 12 })
              .onChange((v: string) => this.phone = v)

              TextInput({ placeholder: '地址', text: this.address })
                .width('100%')
                .height(44)
                .onChange((v: string) => this.address = v)
            }
            .width('100%')
            .padding(16)
            .backgroundColor(Color.White)
            .borderRadius(12)
            .margin({ top: 10, left: 16, right: 16 })
            .shadow({ radius: 6, color: '#14000000', offsetY: 2 })

          // 修改密码
          Column() {
            Text('修改密码')
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .margin({ bottom: 12 })

            TextInput({ placeholder: '当前密码（未设置可留空）', text: this.currentPassword })
              .width('100%')
              .height(44)
              .margin({ bottom: 12 })
              .onChange((v: string) => this.currentPassword = v)

            TextInput({ placeholder: '新密码', text: this.newPassword })
              .width('100%')
              .height(44)
              .margin({ bottom: 12 })
              .onChange((v: string) => this.newPassword = v)

            TextInput({ placeholder: '确认新密码', text: this.confirmPassword })
              .width('100%')
              .height(44)
              .onChange((v: string) => this.confirmPassword = v)

            Button('保存新密码')
              .width('100%')
              .height(44)
              .backgroundColor('#2196F3')
              .fontColor(Color.White)
              .borderRadius(8)
              .margin({ top: 12 })
              .onClick(() => this.changePassword())
          }
          .width('100%')
          .padding(16)
          .backgroundColor(Color.White)
          .borderRadius(12)
          .margin({ top: 10, left: 16, right: 16 })
          .shadow({ radius: 6, color: '#14000000', offsetY: 2 })

            // 保存与登出
            Column() {
              Button('保存信息')
                .width('100%')
                .height(44)
                .backgroundColor('#2196F3')
                .fontColor(Color.White)
                .borderRadius(8)
                .onClick(() => this.saveProfile())

              Button('退出登录')
                .width('100%')
                .height(44)
                .backgroundColor('#FF7043')
                .fontColor(Color.White)
                .borderRadius(8)
                .margin({ top: 12 })
                .onClick(() => this.logout())
            }
            .width('100%')
            .padding({ left: 16, right: 16, top: 16, bottom: 20 })
          }
        }
        .layoutWeight(1)
        .backgroundColor('#F5F5F5')
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }

  @Builder
  GenderChip(label: string) {
    Text(label)
      .fontSize(14)
      .fontColor(this.gender === label ? Color.White : '#333333')
      .backgroundColor(this.gender === label ? '#2196F3' : '#F0F0F0')
      .padding({ left: 14, right: 14, top: 8, bottom: 8 })
      .borderRadius(16)
      .margin({ right: 10 })
      .onClick(() => this.gender = label)
  }
}

