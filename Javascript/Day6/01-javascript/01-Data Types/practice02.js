//1. copoy by value vs copy by reference
const a = {firstName: 'Elen', salary: 10_000}
const b = a;
b.salary = 50_000;

console.log(a.salary); //?
console.log(a === b); //?

for (i=0; i < 2; i++){
    const c = i + 1;
    console.log(c)
}

const ori = { firstName: 'Ellen', salary: 10_000, hireDate: new Date('2026-12-3') }

const copy1 = { ...ori}
copy1.salary=1

console.log(ori);
console.log(copy1)