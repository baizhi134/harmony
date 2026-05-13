import { router, promptAction } from '@kit.ArkUI';
import { OrderItem, Order } from '../model/Order';
import { Product } from '../model/Product';
import { DataStore } from '../utils/DataStore';

@Entry
@Component
struct OrderConfirm {
  @State orderItems: OrderItem[] = [];
  @State totalAmount: number = 0;
  @State receiverName: string = '';
  @State receiverPhone: string = '';
  @State receiverAddress: string = '';
  @State selectedPayment: string = '微信支付';
  @State isFromCart: boolean = false;
  @State hasDefaultAddress: boolean = false;

  async aboutToAppear(): Promise<void> {
    const state = router.getState();
    if (state && state.params) {
      const params = state.params as Record<string, Object>;
      this.isFromCart = params['fromCart'] as boolean || false;

      // 从购物车结算
      if (this.isFromCart) {
        const itemsData = params['items'] as Array<Record<string, Object>>;
        if (itemsData) {
          this.orderItems = itemsData.map(item => {
            const productData = item['product'] as Record<string, Object>;
            const product = new Product(
              productData['id'] as string,
              productData['name'] as string,
              productData['price'] as number,
              productData['image'] as string,
              productData['description'] as string,
              productData['stock'] as number,
              productData['sales'] as number
            );
            return new OrderItem(product, item['quantity'] as number);
          });
        }
      } else {
        // 立即购买
        const productData = params['product'] as Record<string, Object>;
        const quantity = params['quantity'] as number;
        if (productData) {
          const product = new Product(
            productData['id'] as string,
            productData['name'] as string,
            productData['price'] as number,
            productData['image'] as string,
            productData['description'] as string,
            productData['stock'] as number,
            productData['sales'] as number
          );
          this.orderItems = [new OrderItem(product, quantity)];
        }
      }

      this.calculateTotal();
    }

    // 加载用户信息
    const dataStore = DataStore.getInstance();
    const login = await dataStore.getLoginStatus();
    const phone = login.phone ?? '';
    const userInfo = await dataStore.getUserByPhone(phone);
    if (userInfo) {
      this.receiverName = userInfo.name;
      this.receiverPhone = userInfo.phone;
      this.receiverAddress = userInfo.address;
      this.hasDefaultAddress = !!(userInfo.address || userInfo.name || userInfo.phone);
    }
  }

  calculateTotal(): void {
    this.totalAmount = 0;
    this.orderItems.forEach(item => {
      this.totalAmount += item.getTotalPrice();
    });
  }

  async submitOrder(): Promise<void> {
    // 验证表单
    if (!this.receiverName.trim()) {
      promptAction.openToast({ message: '请输入收货人姓名', duration: 2000 });
      return;
    }
    if (!this.receiverPhone.trim()) {
      promptAction.openToast({ message: '请输入联系电话', duration: 2000 });
      return;
    }
    if (!/^1[3-9]\d{9}$/.test(this.receiverPhone)) {
      promptAction.openToast({ message: '请输入正确的手机号码', duration: 2000 });
      return;
    }
    if (!this.receiverAddress.trim()) {
      promptAction.openToast({ message: '请输入收货地址', duration: 2000 });
      return;
    }

    try {
      const dataStore = DataStore.getInstance();

      // 保存用户信息以便下次使用
      await dataStore.saveUserInfo(this.receiverName, this.receiverPhone, this.receiverAddress);

      // 创建订单
      const orderId = 'ORDER' + Date.now();
      const order = new Order(
        orderId,
        this.orderItems,
        this.totalAmount,
        this.receiverName,
        this.receiverPhone,
        this.receiverAddress,
        this.selectedPayment
      );

      // 保存订单
      await dataStore.saveOrder(order);

      // 如果是从购物车结算，清空购物车中已购买的商品
      if (this.isFromCart) {
        const cartItems = await dataStore.getCart();
        const purchasedIds = new Set(this.orderItems.map(item => item.product.id));
        const remainingItems = cartItems.filter(item => !purchasedIds.has(item.product.id));
        await dataStore.saveCart(remainingItems);
      }

      // 跳转到订单成功页面
      router.replaceUrl({
        url: 'pages/OrderSuccess',
        params: { orderId: orderId }
      });
    } catch (err) {
      promptAction.openToast({ message: '订单提交失败，请重试', duration: 2000 });
    }
  }

  build() {
    Column() {
      // 顶部导航栏
      Row() {
        Text('←')
          .fontSize(24)
          .fontColor(Color.White)
          .onClick(() => {
            router.back();
          })

        Text('确认订单')
          .fontSize(18)
          .fontColor(Color.White)
          .margin({ left: 16 })
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })
      .backgroundColor('#2196F3')
      .alignItems(VerticalAlign.Center)

      Scroll() {
        Column() {
          // 收货地址
          Column() {
            Row() {
              Text('📍')
                .fontSize(20)
              Text('收货地址')
                .fontSize(16)
                .fontWeight(FontWeight.Bold)
                .margin({ left: 8 })
            }
            .width('100%')
            .margin({ bottom: 16 })

            TextInput({ placeholder: '收货人姓名', text: this.receiverName })
              .width('100%')
              .height(44)
              .margin({ bottom: 12 })
              .onChange((value: string) => {
                this.receiverName = value;
              })

            TextInput({ placeholder: '联系电话', text: this.receiverPhone })
              .width('100%')
              .height(44)
              .type(InputType.PhoneNumber)
              .maxLength(11)
              .margin({ bottom: 12 })
              .onChange((value: string) => {
                this.receiverPhone = value;
              })

            TextInput({ placeholder: '详细地址', text: this.receiverAddress })
              .width('100%')
              .height(44)
              .onChange((value: string) => {
                this.receiverAddress = value;
              })

            if (this.hasDefaultAddress) {
              Button('使用默认地址')
                .width('100%')
                .height(40)
                .backgroundColor('#F0F7FF')
                .fontColor('#2196F3')
                .borderRadius(8)
                .margin({ top: 10 })
                .onClick(async () => {
                  const ds = DataStore.getInstance();
                  const info = await ds.getUserInfo();
                  if (info) {
                    this.receiverName = info.name;
                    this.receiverPhone = info.phone;
                    this.receiverAddress = info.address;
                    promptAction.openToast({ message: '已填充默认地址', duration: 1500 });
                  } else {
                    promptAction.openToast({ message: '未保存默认地址', duration: 1500 });
                  }
                })
            }
          }
          .width('100%')
          .padding(16)
          .backgroundColor(Color.White)
          .borderRadius(12)
          .margin({ top: 10 })

          // 商品列表
          Column() {
            Row() {
              Text('📦')
                .fontSize(20)
              Text('商品清单')
                .fontSize(16)
                .fontWeight(FontWeight.Bold)
                .margin({ left: 8 })
            }
            .width('100%')
            .margin({ bottom: 12 })

            ForEach(this.orderItems, (item: OrderItem) => {
              Row() {
                // 商品图片
                Image($r(`app.media.${item.product.image}`))
                  .width(60)
                  .height(60)
                  .borderRadius(8)
                  .objectFit(ImageFit.Cover)

                // 商品信息
                Column() {
                  Text(item.product.name)
                    .fontSize(14)
                    .maxLines(2)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })

                  Row() {
                    Text(`¥${item.product.price}`)
                      .fontSize(14)
                      .fontColor('#FF5722')
                    Text(`x${item.quantity}`)
                      .fontSize(14)
                      .fontColor('#666666')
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
              .padding({ top: 12, bottom: 12 })
              .borderRadius(8)
            })
          }
          .width('100%')
          .padding(16)
          .backgroundColor(Color.White)
          .borderRadius(12)
          .margin({ top: 10 })

          // 支付方式
          Column() {
            Row() {
              Text('💳')
                .fontSize(20)
              Text('支付方式')
                .fontSize(16)
                .fontWeight(FontWeight.Bold)
                .margin({ left: 8 })
            }
            .width('100%')
            .margin({ bottom: 12 })

            Column() {
              Row() {
                Radio({ value: 'wechat', group: 'payment' })
                  .checked(this.selectedPayment === '微信支付')
                  .onChange((isChecked: boolean) => {
                    if (isChecked) {
                      this.selectedPayment = '微信支付';
                    }
                  })
                Text('微信支付')
                  .fontSize(15)
                  .margin({ left: 8 })
              }
              .width('100%')
              .padding({ top: 12, bottom: 12 })

              Divider()

              Row() {
                Radio({ value: 'alipay', group: 'payment' })
                  .checked(this.selectedPayment === '支付宝')
                  .onChange((isChecked: boolean) => {
                    if (isChecked) {
                      this.selectedPayment = '支付宝';
                    }
                  })
                Text('支付宝')
                  .fontSize(15)
                  .margin({ left: 8 })
              }
              .width('100%')
              .padding({ top: 12, bottom: 12 })
            }
            .width('100%')
          }
          .width('100%')
          .padding(16)
          .backgroundColor(Color.White)
          .borderRadius(12)
          .margin({ top: 10, bottom: 10 })
        }
        .padding({ left: 16, right: 16 })
      }
      .layoutWeight(1)
      .scrollBar(BarState.Auto)
      .backgroundColor('#F5F5F5')

      // 底部提交栏
      Row() {
        Column() {
          Row() {
            Text('合计：')
              .fontSize(14)
              .fontColor('#333333')
            Text(`¥${this.totalAmount.toFixed(2)}`)
              .fontSize(20)
              .fontColor('#FF5722')
              .fontWeight(FontWeight.Bold)
          }
        }

        Button('提交订单')
          .fontSize(16)
          .fontColor(Color.White)
          .backgroundColor('#2196F3')
          .borderRadius(24)
          .height(48)
          .width(140)
          .margin({ left: 'auto' })
          .onClick(() => {
            this.submitOrder();
          })
      }
      .width('100%')
      .height(80)
      .padding({ left: 16, right: 16 })
      .backgroundColor(Color.White)
      .alignItems(VerticalAlign.Center)
      .shadow({ radius: 8, color: '#1F000000', offsetY: -2 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }
}

