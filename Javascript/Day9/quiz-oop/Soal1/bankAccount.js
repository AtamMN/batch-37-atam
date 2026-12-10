//1. Encapsulation & Getter/Setter
export default class BankAccount {
  #accountNumber;
  #ownerName;
  #balance = 0;

  constructor(accountNumber, ownerName, balance = 0) {
    if (typeof balance !== "number" || balance < 0) throw new RangeError("Saldo awal tidak boleh negatif");

    this.#accountNumber = accountNumber;
    this.#ownerName = ownerName;
    this.#balance = balance;
  }

  //Read-only
  get accountNumber() {
    return this.#accountNumber;
  }

  get balance() {
    return this.#balance;
  }

  deposit(dAmount) {
    if (dAmount <= 0) {
      throw new RangeError("Jumlah deposit harus lebih dari 0");
    }
    if(typeof dAmount !== "number"){
      throw new Error("Tipe data harus Number")
    }
    this.#balance += dAmount;
  }

  withdraw(wAmount) {
    if (typeof wAmount !== "number" || wAmount <= 0) {
      throw new RangeError("Jumlah penarikan harus lebih dari 0");
    }
    if (wAmount > this.#balance) {
      throw new RangeError("Saldo tidak mencukupi");
    }
    this.#balance -= wAmount;
  }

  toJSON() {
    return {
      accountNumber: this.#accountNumber,
      ownerName: this.#ownerName,
      balance: this.#balance,
    };
  }
}
