//1. create object department
const dept1 = {departmentId:1,departmentName:'Admin'}
const dept2 = {departmentId:2,departmentName:'Marketing'}
const dept3 = {departmentId:3,departmentName:'Purchasing'}

//2.destructring deparments
const {departmentId,departmentName} = dept1

console.log(`${departmentId} - ${departmentName}`)


//2. insert into list department

const departments= [dept1,dept2,dept3]

departments.forEach(element => {
    console.log(element)
});