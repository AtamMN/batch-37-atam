//02. object data type
// copy by value vs copy by reference (identik = share address)
const a = { firstName: 'Elen', salary: 10_000 }
const b = a;
b.salary = 50_000;

console.log(a.salary); //? 50_000
console.log(a === b); //? true

for (let i = 0; i < 5; i++) {
    const element = i;   // create & destroy -> immutable
    console.log(element)
}

//2. copy antar object using spread operator

const ori = { firstName: 'Ellen', salary: 10_000, hireDate: new Date('2026-12-3') }

const copy1 = {...ori} //spread operator
copy1.firstName="Dian" //primitive type copy okay
copy1.salary= 5000; //primitive type copy okay
copy1.hireDate.setFullYear(2020) //hireDate : Date

console.log(ori);
console.log(copy1)

//2. copy antar object using structureclone agar bisa deep copy
const ori2 = { firstName: 'Wenny', salary: 10_000, hireDate: new Date('2026-12-3') }

const copy2 = structuredClone(ori2)
copy2.firstName="Asep" 
copy2.salary= 7000; 
copy2.hireDate.setFullYear(2023) 
console.log(ori2);
console.log(copy2)

//re-assignment
/* copy2 = { firstName: 'Budi', salary: 10_000, hireDate: new Date('2026-12-3') }
console.log(copy2) */


//3. let vs const
let arr1=[1,2,3] // initial
arr1=[4,5,6] //re-assignment
console.log(arr1)

const arr2 =[10,20]
//arr2 =[5,5] //ini pasti error, karena re-assignment pada constant
//console.log(arr2)

arr2.push(18)
console.log(arr2)