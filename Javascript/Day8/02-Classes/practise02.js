export default class Employee {
    // static = dimiliki oleh class EMPLOYEE, bukan object
    static STATUS = ['ACTIVE','ON_LEAVE'];
    static TYPES = ['PERMANENT','CONTRACT','INTERN','PROBATION'];
    static MAX_SALARY = 1_000_000;
    
    // tanda # : private
    static #nextId=1;

    // encapsulation, dimana salary tidak boleh diakses langsung
    // harus via get/set
    #salary=0


    constructor({
        employeeId,
        firstName,lastName,email,phoneNumber=null,
        hireDate,jobId,salary,
        managerId=null,departmentId=null,
        employmentStatus = 'ACTIVE',
        employementType='PERMANENT',
        terminationDate = null
    } = {} ){

        if (!lastName) throw new TypeError('LastName wajib diisi');
        
        if (!Employee.STATUS.includes(employmentStatus))
            throw new TypeError(`employment status tidak valid: ${employmentStatus}`)

        if (employeeId == null){
            employeeId = Employee.#nextId++;
        }else{
            Employee.#nextId = employeeId++;
        }

        this.salary = salary;

        this.employeeId = employeeId;
        this.firstName = firstName;
        this.lastName= lastName;
        this.email = email;
        this.phoneNumber = phoneNumber;
        this.hireDate = hireDate;
        this.jobId = jobId;
        this.managerId = managerId;
        this.departmentId=departmentId;
        this.employmentStatus=employmentStatus;
        this.employementType=employementType;
        this.terminationDate = terminationDate;

        
    }

    // method
    fullName(){
        return `${this.firstName} ${this.lastName}`.trim();
    }

    // getter setter
    get salary(){
        return this.#salary;
    }

    set salary(value){
        if (value >= Employee.MAX_SALARY){
            throw new RangeError('salary melebihi numeric(8,2)');
        }
        this.#salary = Math.round(value*100) /100;
    }

    toJson(){
        return {
            employeeId:this.employeeId,
            salary:this.salary 
        }
    }

}

export class Manager extends Employee{
    #teams =[];
    //1. gunakan constructor default

    //2. gunakan constructor super jika ada properti tambahan di class Manager contoh : bonus 
    /* constructor({
        employeeId,
        firstName,
        lastName,
        salary,
        bonus
    }={}){
        super(employeeId,firstName,lastName,salary) //super tuk akses property class Employee
        this.bonus = bonus;
    } */
    

    //3. malas ngtik, yg simple
   constructor(props ={}){
    super(props);
    this.bonus = this.bonus;
   }
    
    

    addMemberTeam (emp){
        if (!(emp instanceof Employee)) throw new TypeError('bawahan harus berupa employee');
        if (this.employeeId === emp.employeeId) throw new TypeError('employee ga bisa jadi manager dirinya sendiri');

        emp.managerId = this.employeeId;

        this.#teams.push(emp);
    }

    get teams(){
        return [...this.#teams]
    }

    toJson(){
        return {
            teams: this.#teams
        }
    }
}

//compositon
//association

//association : one to one, one2many
export class Deparment{
    constructor({departmentId,departmentName,employees=[]}={}){
        this.departmentId = departmentId;
        this.departmentName = departmentName;

        this.employees = employees.map(
            employee => employee instanceof Employee 
            ? employee
            :new Employee(employee)
        );
    }
}
