//1. Encapsulation & Getter/Setter
import BankAccount from "./bankAccount.js";

const acc = new BankAccount("ACC-1001", "Kang Dian", 1000000);
acc.deposit(5000);
console.log(acc.balance);
console.log(JSON.stringify(acc.toJSON()));
try {
  acc.withdraw(2000000);
} catch (err) {
  console.log("ERROR:", err.message);
}