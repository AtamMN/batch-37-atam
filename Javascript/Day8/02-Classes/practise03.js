import Employee from "./practise02.js"

import { Manager,Deparment } from "./practise02.js";

// employeeId : 1
const emp1 = new Employee({
    lastName: "erin",
    firstName: "Kang",
    salary: 100,
    employmentStatus: 'ACTIVE'
});

emp1.salary = 500_000;

console.log(emp1.salary)
console.log(emp1.toJson())

// employeeId : 2
const emp2 = new Employee({
    lastName: "erin",
    firstName: "Kang",
    salary: 200,
    employmentStatus: 'ACTIVE'
});

const emp3 = new Employee({
    lastName: "erin",
    firstName: "Kang",
    salary: 30,
    employmentStatus: 'ACTIVE'
})

let employees = [emp1, emp2, emp3]

console.log(employees)
/* 
const empEmpty = new Employee({lastName:'nadya'});

console.log(emp1)
console.log(empEmpty) */


// cara panggil / buat object manager
const eka = new Manager({
    lastName: "nugroho",
    firstName: "eka",
    salary: 300,
    employmentStatus: 'ACTIVE'
});

eka.addMemberTeam(emp1);
eka.addMemberTeam(emp2);
eka.addMemberTeam(emp3);

console.log(eka.fullName());
console.log(eka.toJson())

const departments = new Deparment({
    departmentId:1,
    departmentName: "IT",
    employees:[emp1,emp2,emp3,eka]
})

console.log(departments);