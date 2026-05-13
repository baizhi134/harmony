import { router } from '@kit.ArkUI';
import { Order, OrderItem } from '../model/Order';
import { DataStore } from '../utils/DataStore';

@Entry
@Component
struct OrderSuccess {
  @State order?: Order = undefined;
  private orderId: string = '';

  async aboutToAppear(): Promise<void> {
    const state = router.getState();
    if (state && state.params) {
      const params = state.params as Record<string, Object>;
      this.orderId = params['orderId'] as string;
    }

    // 加载订单信息
    const dataStore = DataStore.getInstance();
    const orderData = await dataStore.getOrderById(this.orderId);
    if (orderData !== null) {
      this.order = orderData;
    }
  }

  build() {
    Column() {
      // 顶部导航栏
      Row() {
        Text('订单详情')
          .fontSize(18)
          .fontColor(Color.White)
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })
      .backgroundColor('#2196F3')
      .justifyContent(FlexAlign.Center)

      Scroll() {
        Column() {
          // 成功提示
          Column() {
            Text('✅')
              .fontSize(80)
              .margin({ top: 40, bottom: 20 })

            Text('订单提交成功！')
              .fontSize(24)
              .fontWeight(FontWeight.Bold)
              .margin({ bottom: 12 })

            Text('感谢您的购买')
              .fontSize(16)
              .fontColor('#666666')
              .margin({ bottom: 40 })
          }
          .width('100%')

          if (this.order) {
            // 订单信息
            Column() {
              Row() {
                Text('订单编号')
                  .fontSize(14)
                  .fontColor('#666666')
                Text(this.order.id)
                  .fontSize(14)
                  .fontColor('#333333')
                  .margin({ left: 'auto' })
              }
              .width('100%')
              .margin({ bottom: 12 })

              Row() {
                Text('下单时间')
                  .fontSize(14)
                  .fontColor('#666666')
                Text(this.order.createTime)
                  .fontSize(14)
                  .fontColor('#333333')
                  .margin({ left: 'auto' })
              }
              .width('100%')
              .margin({ bottom: 12 })

              Row() {
                Text('订单金额')
                  .fontSize(14)
                  .fontColor('#666666')
                Text(`¥${this.order.totalAmount.toFixed(2)}`)
                  .fontSize(16)
                  .fontColor('#FF5722')
                  .fontWeight(FontWeight.Bold)
                  .margin({ left: 'auto' })
              }
              .width('100%')
              .margin({ bottom: 12 })

              Divider()
                .margin({ top: 12, bottom: 12 })

              Row() {
                Text('收货人')
                  .fontSize(14)
                  .fontColor('#666666')
                Text(this.order.receiverName)
                  .fontSize(14)
                  .fontColor('#333333')
                  .margin({ left: 'auto' })
              }
              .width('100%')
              .margin({ bottom: 12 })

              Row() {
                Text('联系电话')
                  .fontSize(14)
                  .fontColor('#666666')
                Text(this.order.receiverPhone)
                  .fontSize(14)
                  .fontColor('#333333')
                  .margin({ left: 'auto' })
              }
              .width('100%')
              .margin({ bottom: 12 })

              Row() {
                Text('收货地址')
                  .fontSize(14)
                  .fontColor('#666666')
                  .layoutWeight(1)
                Text(this.order.receiverAddress)
                  .fontSize(14)
                  .fontColor('#333333')
                  .textAlign(TextAlign.End)
                  .layoutWeight(2)
                  .margin({ left: 16 })
              }
              .width('100%')
              .alignItems(VerticalAlign.Top)
              .margin({ bottom: 12 })

              Divider()
                .margin({ top: 12, bottom: 12 })

              Row() {
                Text('支付方式')
                  .fontSize(14)
                  .fontColor('#666666')
                Text(this.order.paymentMethod)
                  .fontSize(14)
                  .fontColor('#333333')
                  .margin({ left: 'auto' })
              }
              .width('100%')
            }
            .width('100%')
            .padding(20)
            .backgroundColor(Color.White)
            .borderRadius(12)
            .margin({ bottom: 20 })

            // 商品列表
            Column() {
              Text('商品清单')
                .fontSize(16)
                .fontWeight(FontWeight.Bold)
                .width('100%')
                .margin({ bottom: 16 })

              ForEach(this.order.items, (item: OrderItem) => {
                Row() {
                  Image($r(`app.media.${item.product.image}`))
                    .width(60)
                    .height(60)
                    .borderRadius(8)
                    .objectFit(ImageFit.Cover)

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
              })
            }
            .width('100%')
            .padding(20)
            .backgroundColor(Color.White)
            .borderRadius(12)
            .margin({ bottom: 20 })
          }
        }
        .padding(16)
      }
      .layoutWeight(1)
      .scrollBar(BarState.Auto)
      .backgroundColor('#F5F5F5')

      // 底部按钮
      Row() {
        Button('继续逛逛')
          .fontSize(16)
          .fontColor('#2196F3')
          .backgroundColor(Color.White)
          .borderRadius(24)
          .height(48)
          .layoutWeight(1)
          .border({ width: 1, color: '#2196F3' })
          .margin({ right: 8 })
          .onClick(() => {
            router.replaceUrl({ url: 'pages/Index' });
          })

        Button('查看订单')
          .fontSize(16)
          .fontColor(Color.White)
          .backgroundColor('#2196F3')
          .borderRadius(24)
          .height(48)
          .layoutWeight(1)
          .margin({ left: 8 })
          .onClick(() => {
            router.pushUrl({ url: 'pages/OrderList' });
          })
      }
      .width('100%')
      .padding(16)
      .backgroundColor(Color.White)
      .shadow({ radius: 8, color: '#1F000000', offsetY: -2 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }
}

