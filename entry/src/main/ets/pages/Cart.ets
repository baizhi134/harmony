import { router, promptAction } from '@kit.ArkUI';
import { CartItem } from '../model/Product';
import { DataStore } from '../utils/DataStore';

// 商品数据接口（用于路由传参）
interface ProductParams {
  id: string;
  name: string;
  price: number;
  image: string;
  description: string;
  stock: number;
  sales: number;
}

// 购物车项数据接口（用于路由传参）
interface CartItemParams {
  product: ProductParams;
  quantity: number;
}

@Entry
@Component
struct Cart {
  @State cartItems: CartItem[] = [];
  @State selectedItems: Set<string> = new Set();
  @State totalPrice: number = 0;
  @State isAllSelected: boolean = false;

  async aboutToAppear() {
    await this.loadCart();
  }

  async loadCart() {
    const dataStore = DataStore.getInstance();
    this.cartItems = await dataStore.getCart();
    this.calculateTotal();
  }

  async updateCart() {
    const dataStore = DataStore.getInstance();
    await dataStore.saveCart(this.cartItems);
    this.calculateTotal();
  }

  calculateTotal() {
    this.totalPrice = 0;
    this.cartItems.forEach(item => {
      if (this.selectedItems.has(item.product.id)) {
        this.totalPrice += item.product.price * item.quantity;
      }
    });
  }

  toggleSelectAll() {
    if (this.isAllSelected) {
      this.selectedItems.clear();
      this.isAllSelected = false;
    } else {
      this.cartItems.forEach(item => {
        this.selectedItems.add(item.product.id);
      });
      this.isAllSelected = true;
    }
    this.calculateTotal();
  }

  toggleSelectItem(productId: string) {
    if (this.selectedItems.has(productId)) {
      this.selectedItems.delete(productId);
    } else {
      this.selectedItems.add(productId);
    }
    this.isAllSelected = this.selectedItems.size === this.cartItems.length;
    this.calculateTotal();
  }

  async removeSelectedItems(): Promise<void> {
    if (this.selectedItems.size === 0) {
      promptAction.openToast({
        message: '请先选择商品',
        duration: 2000
      });
      return;
    }

    this.cartItems = this.cartItems.filter(item => !this.selectedItems.has(item.product.id));
    this.selectedItems.clear();
    this.isAllSelected = false;
    await this.updateCart();

    promptAction.openToast({
      message: '删除成功',
      duration: 2000
    });
  }

  async changeQuantity(productId: string, delta: number): Promise<void> {
    const item = this.cartItems.find(item => item.product.id === productId);
    if (item) {
      const newQuantity = item.quantity + delta;
      if (newQuantity < 1) {
        promptAction.openToast({
          message: '数量不能小于1',
          duration: 2000
        });
        return;
      }
      if (newQuantity > item.product.stock) {
        promptAction.openToast({
          message: '超过库存数量',
          duration: 2000
        });
        return;
      }
      item.quantity = newQuantity;
      await this.updateCart();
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

        Text('购物车')
          .fontSize(18)
          .fontColor(Color.White)
          .margin({ left: 16 })
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })
      .backgroundColor('#2196F3')
      .alignItems(VerticalAlign.Center)

      if (this.cartItems.length > 0) {
        // 购物车列表
        List({ space: 10 }) {
          ForEach(this.cartItems, (item: CartItem) => {
            ListItem() {
              this.CartItemCard(item)
            }
          })
        }
        .layoutWeight(1)
        .padding({ left: 16, right: 16, top: 10, bottom: 10 })
        .backgroundColor('#F5F5F5')

        // 底部结算栏
        Column() {
          Divider()
            .color('#EEEEEE')

          Row() {
            // 全选
            Row() {
              Checkbox()
                .select(this.isAllSelected)
                .onChange((value: boolean) => {
                  this.toggleSelectAll();
                })

              Text('全选')
                .fontSize(14)
                .margin({ left: 8 })
            }
            .onClick(() => {
              this.toggleSelectAll();
            })

            // 删除按钮
            Text('删除')
              .fontSize(14)
              .fontColor('#FF5722')
              .margin({ left: 24 })
              .onClick(() => {
                this.removeSelectedItems();
              })

            // 合计
            Column() {
              Row() {
                Text('合计：')
                  .fontSize(14)
                  .fontColor('#333333')
                Text(`¥${this.totalPrice.toFixed(2)}`)
                  .fontSize(20)
                  .fontColor('#FF5722')
                  .fontWeight(FontWeight.Bold)
              }
            }
            .margin({ left: 'auto' })

            // 结算按钮
            Button('结算')
              .fontSize(16)
              .fontColor(Color.White)
              .backgroundColor('#2196F3')
              .borderRadius(24)
              .height(44)
              .width(100)
              .margin({ left: 16 })
              .onClick(() => {
                if (this.selectedItems.size === 0) {
                  promptAction.openToast({
                    message: '请先选择商品',
                    duration: 2000
                  });
                } else {
                  // 获取选中的商品
                  const selectedCartItems = this.cartItems.filter(item => 
                    this.selectedItems.has(item.product.id)
                  );
                  
                  // 转换为可序列化的数据
                  const items: CartItemParams[] = selectedCartItems.map(item => {
                    const productData: ProductParams = {
                      id: item.product.id,
                      name: item.product.name,
                      price: item.product.price,
                      image: item.product.image,
                      description: item.product.description,
                      stock: item.product.stock,
                      sales: item.product.sales
                    };
                    const itemData: CartItemParams = {
                      product: productData,
                      quantity: item.quantity
                    };
                    return itemData;
                  });
                  
                  // 跳转到订单确认页面
                  router.pushUrl({
                    url: 'pages/OrderConfirm',
                    params: {
                      fromCart: true,
                      items: items
                    }
                  });
                }
              })
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 12, bottom: 12 })
          .alignItems(VerticalAlign.Center)
        }
        .width('100%')
        .backgroundColor(Color.White)
        .shadow({ radius: 8, color: '#1F000000', offsetY: -2 })
      } else {
        // 空购物车
        Column() {
          Text('🛒')
            .fontSize(80)
            .margin({ bottom: 16 })
          Text('购物车是空的')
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
              router.back();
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
  CartItemCard(item: CartItem) {
    Row() {
      // 选择框
      Checkbox()
        .select(this.selectedItems.has(item.product.id))
        .onChange((value: boolean) => {
          this.toggleSelectItem(item.product.id);
        })
        .margin({ right: 12 })

      // 商品图片
      Image($r(`app.media.${item.product.image}`))
        .width(80)
        .height(80)
        .borderRadius(8)
        .objectFit(ImageFit.Cover)

      // 商品信息
      Column() {
        Text(item.product.name)
          .fontSize(15)
          .fontWeight(FontWeight.Bold)
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        Row() {
          Text(`¥${item.product.price}`)
            .fontSize(16)
            .fontColor('#FF5722')
            .fontWeight(FontWeight.Bold)

          // 数量控制
          Row() {
            Text('-')
              .fontSize(18)
              .width(28)
              .height(28)
              .textAlign(TextAlign.Center)
              .backgroundColor('#F5F5F5')
              .borderRadius(4)
              .onClick(() => {
                this.changeQuantity(item.product.id, -1);
              })

            Text(item.quantity.toString())
              .fontSize(14)
              .width(36)
              .textAlign(TextAlign.Center)

            Text('+')
              .fontSize(18)
              .width(28)
              .height(28)
              .textAlign(TextAlign.Center)
              .backgroundColor('#F5F5F5')
              .borderRadius(4)
              .onClick(() => {
                this.changeQuantity(item.product.id, 1);
              })
          }
          .margin({ left: 'auto' })
        }
        .width('100%')
        .margin({ top: 8 })
        .alignItems(VerticalAlign.Center)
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
  }
}
