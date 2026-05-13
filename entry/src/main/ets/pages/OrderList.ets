import { router } from '@kit.ArkUI';
import { DataStore } from '../utils/DataStore';

interface OrderData {
  id: string;
  items: OrderItemData[];
  totalAmount: number;
  receiverName: string;
  receiverPhone: string;
  receiverAddress: string;
  paymentMethod: string;
  status: string;
  createTime: string;
}

interface OrderItemData {
  productId: string;
  productName: string;
  productPrice: number;
  productImage: string;
  productDescription: string;
  productStock: number;
  productSales: number;
  quantity: number;
}

@Entry
@Component
struct OrderList {
  @State orders: OrderData[] = [];

  async aboutToAppear(): Promise<void> {
    await this.loadOrders();
  }

  async loadOrders(): Promise<void> {
    const dataStore = DataStore.getInstance();
    const ordersData = await dataStore.getOrders();
    this.orders = ordersData.reverse(); // 最新订单在前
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

        Text('我的订单')
          .fontSize(18)
          .fontColor(Color.White)
          .margin({ left: 16 })
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })
      .backgroundColor('#2196F3')
      .alignItems(VerticalAlign.Center)

      if (this.orders.length > 0) {
        List({ space: 10 }) {
          ForEach(this.orders, (order: OrderData) => {
            ListItem() {
              this.OrderCard(order)
            }
          })
        }
        .layoutWeight(1)
        .padding({ left: 16, right: 16, top: 10, bottom: 10 })
        .backgroundColor('#F5F5F5')
      } else {
        Column() {
          Text('📋')
            .fontSize(80)
            .margin({ bottom: 16 })
          Text('暂无订单')
            .fontSize(16)
            .fontColor('#999999')
            .margin({ bottom: 24 })
          Button('去逛逛')
            .fontSize(16)
            .fontColor(Color.White)
            .backgroundColor('#2196F3')
            .borderRadius(24)
            .width(120)
            .height(44)
            .onClick(() => {
              router.replaceUrl({ url: 'pages/Index' });
            })
        }
        .layoutWeight(1)
        .width('100%')
        .justifyContent(FlexAlign.Center)
        .backgroundColor('#F5F5F5')
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }

  @Builder
  OrderCard(order: OrderData) {
    Column() {
      // 订单头部
      Row() {
        Text('订单号：' + order.id)
          .fontSize(12)
          .fontColor('#666666')
        Text(order.status)
          .fontSize(12)
          .fontColor('#2196F3')
          .margin({ left: 'auto' })
      }
      .width('100%')
      .margin({ bottom: 12 })

      // 商品列表
      ForEach(order.items.slice(0, 3), (item: OrderItemData) => {
        Row() {
          Image($r(`app.media.${item.productImage}`))
            .width(60)
            .height(60)
            .borderRadius(8)
            .objectFit(ImageFit.Cover)

          Column() {
            Text(item.productName)
              .fontSize(14)
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })

            Row() {
              Text(`¥${item.productPrice}`)
                .fontSize(14)
                .fontColor('#FF5722')
              Text(`x${item.quantity}`)
                .fontSize(14)
                .fontColor('#666666')
                .margin({ left: 8 })
            }
            .margin({ top: 4 })
          }
          .layoutWeight(1)
          .margin({ left: 12 })
          .alignItems(HorizontalAlign.Start)
        }
        .width('100%')
        .margin({ bottom: 8 })
      })

      if (order.items.length > 3) {
        Text(`还有${order.items.length - 3}件商品...`)
          .fontSize(12)
          .fontColor('#999999')
          .width('100%')
          .margin({ bottom: 8 })
      }

      Divider()
        .margin({ top: 8, bottom: 8 })

      // 订单底部
      Row() {
        Column() {
          Text(order.createTime)
            .fontSize(12)
            .fontColor('#999999')
        }
        .alignItems(HorizontalAlign.Start)

        Row() {
          Text('合计：')
            .fontSize(14)
            .fontColor('#333333')
          Text(`¥${order.totalAmount.toFixed(2)}`)
            .fontSize(16)
            .fontColor('#FF5722')
            .fontWeight(FontWeight.Bold)
        }
        .margin({ left: 'auto' })
      }
      .width('100%')
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(12)
    .shadow({ radius: 4, color: '#1A000000', offsetY: 2 })
  }
}

