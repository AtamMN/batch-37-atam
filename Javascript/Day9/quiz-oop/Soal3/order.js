//3. Composition
export class OrderItem {
  #productName;
  #unitPrice;
  #quantity;
  constructor(productName, unitPrice, quantity) {
if (
      typeof unitPrice !== "number" ||
      Number.isNaN(unitPrice) ||
      unitPrice <= 0 ||
      typeof quantity !== "number" ||
      Number.isNaN(quantity) ||
      quantity <= 0
    ) {
      throw new RangeError("unitPrice dan Quantity harus lebih dari 0");
    }
    this.#productName = productName;
    this.#unitPrice = unitPrice;
    this.#quantity = quantity;
  }
  subtotal() {
    return this.#unitPrice * this.#quantity;
  }
  toJSON() {
    return {
      productName: this.#productName,
      unitPrice: this.#unitPrice,
      quantity: this.#quantity,
      subtotal: this.subtotal(),
    };
  }
}

export default class Order {
  #orderId;
  #items = [];
  constructor(orderId) {
    this.#orderId = orderId;
  }

  addItem(name, price, qty) {
    const item = new OrderItem(name, price, qty);
    this.#items.push(item);
    return item;
  }

  getItems() {
    return [...this.#items];
  }

  totalAmount() {
    return this.#items.reduce((sum, item) => sum + item.subtotal(), 0);
  }

  toJSON() {
    return {
      orderId: this.#orderId,
      itemCount: this.#items.length,
      totalAmount: this.totalAmount(),
      items: this.#items.map((item) => item.toJSON()),
    };
  }
}
