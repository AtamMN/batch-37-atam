//2. Inheritance
export default class Vehicle {
  constructor(brand, model, speed = 0) {
    if (typeof speed !== "number" || Number.isNaN(speed)) {
      throw new Error("Speed harus Number");
    }
    this.brand = brand;
    this.model = model;
    this.speed = speed;
  }

  accelerate(delta) {
    if (typeof delta !== "number" || delta < 0 || Number.isNaN(delta)) {
      throw new RangeError("delta tidak boleh negatif");
    }
    this.speed += delta;
  }

  brake(delta) {
    if (typeof delta !== "number" || delta < 0 || Number.isNaN(delta)) {
      throw new RangeError("delta tidak boleh negatif");
    }
    if (this.speed - delta <= 0) {
      this.speed = 0;
    } else {
      this.speed -= delta;
    }
  }

  info() {
    return `${this.brand} ${this.model} - Speed: ${this.speed} km/h`;
  }

  toJSON() {
    return {
      brand: this.brand,
      model: this.model,
      speed: this.speed,
    };
  }
}

export class ElectricCar extends Vehicle {
  static MIN_BATTERY = 0;
  static MAX_BATTERY = 100;
  #batteryLevel = 100;

  constructor(brand, model, batteryLevel = 100, speed = 0) {
    super(brand, model, speed);
    if (
      typeof batteryLevel !== "number" ||
      Number.isNaN(batteryLevel) ||
      batteryLevel < ElectricCar.MIN_BATTERY ||
      batteryLevel > ElectricCar.MAX_BATTERY
    ) {
      throw new RangeError("Baterai awal harus berada di antara 0 sampai 100");
    }
    this.#batteryLevel = batteryLevel;
  }

  charge(percent) {
    if (typeof percent !== "number" || Number.isNaN(percent)) {
      throw new TypeError("percent baterai harus berupa angka");
    }
    if (
      percent < ElectricCar.MIN_BATTERY ||
      percent > ElectricCar.MAX_BATTERY
    ) {
      throw new RangeError("Baterai harus berada di antara 0 sampai 100");
    }
    if (this.#batteryLevel + percent >= ElectricCar.MAX_BATTERY) {
      this.#batteryLevel = 100;
    } else {
      this.#batteryLevel += percent;
    }
  }

  info() {
    return `${super.info()} | Battery: ${this.#batteryLevel}%`;
  }

  toJSON() {
    return {
      ...super.toJSON(),
      batteryLevel: this.#batteryLevel,
    };
  }
}
