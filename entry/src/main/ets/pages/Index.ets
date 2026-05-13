import { router, promptAction } from '@kit.ArkUI';
import { Product } from '../model/Product';
import { getAllProducts } from '../data/ProductData';
import { DataStore } from '../utils/DataStore';

interface RegionOption {
  name: string;
  code: string;
}

@Entry
@Component
struct Index {
  @State products: Product[] = getAllProducts();
  @State currentTab: number = 0;
  @State isLoggedIn: boolean = false;
  @State showLoginDialog: boolean = true;
  @State region: string = '中国';
  @State countryCode: string = '+86';
  @State phone: string = '';
  @State smsCode: string = '';
  @State sentCode: string = '';
  @State password: string = '';
  @State passwordConfirm: string = '';
  @State agreed: boolean = false;
  @State loginTab: 'login' | 'register' = 'register';
  @State showRegionPicker: boolean = false;
  private regionOptions: RegionOption[] = [
    { name: '中国', code: '+86' },
    { name: '美国', code: '+1' },
    { name: '日本', code: '+81' },
    { name: '中国香港', code: '+852' }
  ];

  async aboutToAppear() {
    // 读取本地登录状态
    const dataStore = DataStore.getInstance();
    const loginStatus = await dataStore.getLoginStatus();
    this.isLoggedIn = loginStatus.loggedIn;
    this.showLoginDialog = !loginStatus.loggedIn;
    this.phone = loginStatus.phone ?? '';
  }

  build() {
    Column() {
      // 顶部导航栏
      Row() {
        Text('手机商城')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor(Color.White)
      }
      .width('100%')
      .height(56)
      .backgroundColor('#2196F3')
      .justifyContent(FlexAlign.Center)

      // 商品列表
      List({ space: 10 }) {
        ForEach(this.products, (product: Product) => {
          ListItem() {
            this.ProductCard(product)
          }
          .onClick(() => {
            if (!this.ensureLogin()) {
              return;
            }
            router.pushUrl({
              url: 'pages/ProductDetail',
              params: { productId: product.id }
            });
          })
        })
      }
      .layoutWeight(1)
      .padding({ left: 16, right: 16, top: 10, bottom: 10 })
      .backgroundColor('#F5F5F5')

      // 底部导航栏
      Row() {
        Column() {
          Text('🏠')
            .fontSize(24)
          Text('首页')
            .fontSize(12)
            .fontColor(this.currentTab === 0 ? '#2196F3' : '#999999')
            .margin({ top: 4 })
        }
        .layoutWeight(1)
        .onClick(() => {
          this.currentTab = 0;
        })

        Column() {
          Text('🛒')
            .fontSize(24)
          Text('购物车')
            .fontSize(12)
            .fontColor(this.currentTab === 1 ? '#2196F3' : '#999999')
            .margin({ top: 4 })
        }
        .layoutWeight(1)
        .onClick(() => {
          if (!this.ensureLogin()) {
            return;
          }
          this.currentTab = 1;
          router.pushUrl({ url: 'pages/Cart' });
        })

        Column() {
          Text('📋')
            .fontSize(24)
          Text('订单')
            .fontSize(12)
            .fontColor(this.currentTab === 2 ? '#2196F3' : '#999999')
            .margin({ top: 4 })
        }
        .layoutWeight(1)
        .onClick(() => {
          if (!this.ensureLogin()) {
            return;
          }
          this.currentTab = 2;
          router.pushUrl({ url: 'pages/OrderList' });
        })

        Column() {
          Text('👤')
            .fontSize(24)
          Text('我的')
            .fontSize(12)
            .fontColor(this.currentTab === 3 ? '#2196F3' : '#999999')
            .margin({ top: 4 })
        }
        .layoutWeight(1)
        .onClick(() => {
          if (!this.ensureLogin()) {
            return;
          }
          this.currentTab = 3;
          router.pushUrl({ url: 'pages/Profile' });
        })
      }
      .width('100%')
      .height(60)
      .backgroundColor(Color.White)
      .justifyContent(FlexAlign.SpaceAround)
      .alignItems(VerticalAlign.Center)
      .shadow({ radius: 8, color: '#1F000000', offsetY: -2 })

      // 登录/注册弹窗（遮罩层）
      if (this.showLoginDialog) {
        this.LoginDialog();
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }

  @Builder
  ProductCard(product: Product) {
    Row() {
      // 商品图片
      Image($r(`app.media.${product.image}`))
        .width(100)
        .height(100)
        .borderRadius(8)
        .objectFit(ImageFit.Cover)

      // 商品信息
      Column() {
        Text(product.name)
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        Text(product.description)
          .fontSize(13)
          .fontColor('#666666')
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .margin({ top: 6 })

        Row() {
          Text(`¥${product.price}`)
            .fontSize(18)
            .fontColor('#FF5722')
            .fontWeight(FontWeight.Bold)

          Text(`已售${product.sales}`)
            .fontSize(12)
            .fontColor('#999999')
            .margin({ left: 'auto' })
        }
        .width('100%')
        .margin({ top: 8 })
      }
      .layoutWeight(1)
      .margin({ left: 12 })
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .padding(12)
    .backgroundColor(Color.White)
    .borderRadius(12)
    .shadow({ radius: 4, color: '#1A000000', offsetY: 2 })
    .onClick(() => {
      if (!this.ensureLogin()) {
        return;
      }
      router.pushUrl({
        url: 'pages/ProductDetail',
        params: { productId: product.id }
      });
    })
  }

  // 登录校验，未登录则弹出登录窗
  ensureLogin(): boolean {
    if (this.isLoggedIn) {
      return true;
    }
    this.showLoginDialog = true;
    promptAction.openToast({ message: '请先登录', duration: 1800 });
    return false;
  }

  // 发送验证码（模拟）
  sendCode() {
    if (!this.phone || this.phone.length < 6) {
      promptAction.openToast({ message: '请输入正确手机号', duration: 1800 });
      return;
    }
    // 简单生成 6 位验证码
    this.sentCode = Math.floor(100000 + Math.random() * 900000).toString();
    promptAction.openToast({ message: `验证码：${this.sentCode}（示例）`, duration: 2000 });
  }

  // 提交登录/注册
  async submitLogin() {
    if (!this.phone) {
      promptAction.openToast({ message: '请填写手机号', duration: 1800 });
      return;
    }
    if (!this.agreed) {
      promptAction.openToast({ message: '请勾选同意协议', duration: 1800 });
      return;
    }

    const dataStore = DataStore.getInstance();
    const userInfo = await dataStore.getUserByPhone(this.phone);

    if (this.loginTab === 'login') {
      // 密码登录
      if (!this.password) {
        promptAction.openToast({ message: '请输入密码', duration: 1800 });
        return;
      }
      if (!userInfo || userInfo.phone !== this.phone || (userInfo.password && userInfo.password !== this.password)) {
        // 兼容无密码老用户，可用验证码登录
        if (this.sentCode && this.smsCode && this.smsCode === this.sentCode) {
          // 允许验证码方式
        } else {
          promptAction.openToast({ message: '账号或密码错误，请先注册', duration: 1800 });
          return;
        }
      }
    } else {
      // 注册
      if (!this.password || !this.passwordConfirm) {
        promptAction.openToast({ message: '请设置密码并确认', duration: 1800 });
        return;
      }
      if (this.password !== this.passwordConfirm) {
        promptAction.openToast({ message: '两次输入的密码不一致', duration: 1800 });
        return;
      }
      if (this.sentCode && this.smsCode !== this.sentCode) {
        promptAction.openToast({ message: '验证码不正确', duration: 1800 });
        return;
      }

      // 保存用户信息（姓名用手机号代替，地址留空）
      await dataStore.saveUserInfo(this.phone, this.phone, '', this.password);
    }

    // 保存登录状态
    await dataStore.saveLoginStatus(true, this.phone);

    // 登录后关闭弹窗
    this.isLoggedIn = true;
    this.showLoginDialog = false;
    this.password = '';
    this.passwordConfirm = '';
    this.smsCode = '';
    promptAction.openToast({ message: this.loginTab === 'login' ? '登录成功' : '注册成功', duration: 1800 });
  }

  // 登录弹窗 UI
  @Builder
  LoginDialog() {
    Stack() {
      // 背景遮罩
      Rect()
        .width('100%')
        .height('100%')
        .backgroundColor('#80000000')
        .onClick(() => {
          // 禁止点击空白关闭，确保登录
        })

      // 弹窗内容
      Column() {
        // 顶部标签
        Row() {
          Text('登录')
            .fontSize(this.loginTab === 'login' ? 20 : 18)
            .fontWeight(this.loginTab === 'login' ? FontWeight.Bold : FontWeight.Normal)
            .fontColor(this.loginTab === 'login' ? '#FF6A00' : '#999999')
            .margin({ right: 16 })
            .onClick(() => { this.loginTab = 'login'; })
          Text('注册')
            .fontSize(this.loginTab === 'register' ? 20 : 18)
            .fontWeight(this.loginTab === 'register' ? FontWeight.Bold : FontWeight.Normal)
            .fontColor(this.loginTab === 'register' ? '#FF6A00' : '#999999')
            .onClick(() => { this.loginTab = 'register'; })
        }
        .margin({ bottom: 24 })

        // 区域选择（静态展示）
        Column() {
          Text('国家/地区')
            .fontSize(12)
            .fontColor('#888888')
          Row() {
            Text(this.region)
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
            Text(this.countryCode)
              .fontSize(14)
              .fontColor('#666666')
              .margin({ left: 8 })
            Text(this.showRegionPicker ? '⌃' : '⌄')
              .fontSize(14)
              .fontColor('#BBBBBB')
              .margin({ left: 'auto' })
          }
        }
        .width('100%')
        .padding({ left: 12, right: 12, top: 10, bottom: 10 })
        .border({ width: 1, color: '#EFEFEF' })
        .borderRadius(8)
        .backgroundColor(Color.White)
        .onClick(() => { this.showRegionPicker = !this.showRegionPicker; })
        if (this.showRegionPicker) {
          Column() {
            ForEach(this.regionOptions, (opt: RegionOption) => {
              Row() {
                Text(opt.name)
                  .fontSize(15)
                Text(opt.code)
                  .fontSize(13)
                  .fontColor('#777777')
                  .margin({ left: 8 })
                if (this.region === opt.name) {
                  Text('✓')
                    .fontSize(14)
                    .fontColor('#FF6A00')
                    .margin({ left: 'auto' })
                }
              }
              .padding({ top: 8, bottom: 8, left: 12, right: 12 })
              .onClick(() => {
                this.region = opt.name;
                this.countryCode = opt.code;
                this.showRegionPicker = false;
              })
            })
          }
          .width('100%')
          .backgroundColor(Color.White)
          .border({ width: 1, color: '#EFEFEF' })
          .borderRadius(8)
          .margin({ top: 6 })
        }

        // 手机号输入
        Row() {
          Column() {
            Text('国家码')
              .fontSize(12)
              .fontColor('#888888')
            Row() {
              Text(this.countryCode)
                .fontSize(16)
              Text('⌄')
                .fontSize(14)
                .fontColor('#BBBBBB')
                .margin({ left: 8 })
            }
          }
          .margin({ right: 16 })

          TextInput({ placeholder: '手机号', text: this.phone })
            .fontSize(16)
            .onChange((value: string) => {
              this.phone = value;
            })
            .width('60%')
        }
        .width('100%')
        .padding({ left: 12, right: 12, top: 12, bottom: 12 })
        .border({ width: 1, color: '#EFEFEF' })
        .borderRadius(8)
        .backgroundColor(Color.White)
        .margin({ top: 12 })

        // 密码输入
        TextInput({ placeholder: this.loginTab === 'login' ? '请输入密码' : '请设置密码', text: this.password })
          .fontSize(16)
          .onChange((value: string) => {
            this.password = value;
          })
          .width('100%')
          .padding({ left: 12, right: 12, top: 12, bottom: 12 })
          .border({ width: 1, color: '#EFEFEF' })
          .borderRadius(8)
          .backgroundColor(Color.White)
          .margin({ top: 12 })

        if (this.loginTab === 'register') {
          TextInput({ placeholder: '请再次输入密码', text: this.passwordConfirm })
            .fontSize(16)
            .onChange((value: string) => {
              this.passwordConfirm = value;
            })
            .width('100%')
            .padding({ left: 12, right: 12, top: 12, bottom: 12 })
            .border({ width: 1, color: '#EFEFEF' })
            .borderRadius(8)
            .backgroundColor(Color.White)
            .margin({ top: 12 })
        }

        // 验证码
        Row() {
          TextInput({ placeholder: '请输入验证码', text: this.smsCode })
            .fontSize(16)
            .onChange((value: string) => {
              this.smsCode = value;
            })
            .layoutWeight(1)

          Button('获取验证码')
            .fontSize(14)
            .fontColor('#FF6A00')
            .backgroundColor(Color.Transparent)
            .onClick(() => this.sendCode())
        }
        .width('100%')
        .padding({ left: 12, right: 12, top: 12, bottom: 12 })
        .border({ width: 1, color: '#EFEFEF' })
        .borderRadius(8)
        .backgroundColor(Color.White)
        .margin({ top: 12 })

        // 协议
        Row() {
          Checkbox()
            .select(this.agreed)
            .onChange((v: boolean) => this.agreed = v)
          Text('已阅读并同意小米帐号使用协议和隐私政策')
            .fontSize(12)
            .fontColor('#555555')
            .margin({ left: 8 })
        }
        .margin({ top: 16 })

        // 提交按钮
        Button(this.loginTab === 'login' ? '登录' : '注册 / 登录')
          .width('100%')
          .height(44)
          .backgroundColor('#FFA96A')
          .fontSize(16)
          .fontColor(Color.White)
          .borderRadius(8)
          .margin({ top: 16 })
          .onClick(() => this.submitLogin())

        // 提示
        Text('收不到验证码？')
          .fontSize(13)
          .fontColor('#FF6A00')
          .margin({ top: 12 })
      }
      .width('88%')
      .padding(20)
      .backgroundColor(Color.White)
      .borderRadius(12)
      .shadow({ radius: 12, color: '#33000000', offsetY: 4 })
    }
    .width('100%')
    .height('100%')
    .position({ x: 0, y: 0 })
  }
}
