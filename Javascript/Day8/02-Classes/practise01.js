// object literal
let employees =[];

const empBad = {firstName: "King", lastName:"Henry", hireDate:'12-12-12',salary:-5}
employees.push(empBad)

console.log(empBad);



//1. gunakan kapital untuk nama kelas, shortcut = syntatic sugar
class Employee{
    //2. initial value
    constructor(firstName,lastName,salary){
        this.firstName=firstName;
        this.lastName=lastName;
        this.salary=salary
    }

    // method
    fullName(){
        return `${this.firstName} ${this.lastName}`.trim();
    }
}

//3. create object employee
const emp1 = new Employee('Kang','Dian',1000);
console.log(emp1.fullName())

const emp2 = new Employee(1500,'dian','kang')

console.log(emp2)

console.log(typeof Employee);
console.log(emp1 instanceof Employee);
console.log(typeof emp1)