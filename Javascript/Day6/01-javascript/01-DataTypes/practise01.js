// 1. primitive data-type
const firstName = 'Elen';
const salary = 15_000_000;
const isActive = true;
const managerId = null;
let phoneNumber; //undefined, value belum diisi

phoneNumber = '081378171';

//2. copy by value
let salaryA= 10_000;
let salaryB = salaryA;

salaryB = 15_0000;

console.log(`Salary A: ${salaryA}`)
console.log(`Salary B: ${salaryB}`) //salaryB: self-copy, ga pengaruh ke salaryA


//3. null vs undefined vs empty string ('') vs 0
console.log(null === undefined)  //?
console.log(null == undefined) //?
console.log('' === null) // empty string
console.log(0 === null) //?
console.log(Boolean('true'),Boolean('xxx'),Boolean(0),Boolean(undefined))

//5. Money Trap
// number di js : floating point
console.log(0.1 + 0.2);
console.log(0.1 + 0.2 === 0.3) //false
//solusi, bisa pake library
const a = 0.1 + 0.2;
const b = 0.3;

console.log(Math.abs(a-b) < Number.EPSILON);
